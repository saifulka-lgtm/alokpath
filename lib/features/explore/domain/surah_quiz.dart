import 'dart:math';

import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// একটি বহুনির্বাচনী প্রশ্ন।
class SurahQuestion {
  const SurahQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
}

/// [count]টি প্রশ্ন বানায়। আয়াত সংখ্যার প্রশ্ন আসে শুধু তখন, যখন [chapters]-এ
/// ১১৪টি সূরার সংখ্যাই আছে (আসল কুরআন-ডেটা); নইলে শুধু নাম ও ক্রমের প্রশ্ন।
List<SurahQuestion> buildSurahQuiz({
  required List<Chapter> chapters,
  required Random random,
  int count = 10,
}) {
  final int total = kSurahNamesBn.length;

  final Map<int, int> counts = <int, int>{
    for (final Chapter c in chapters)
      if (c.number >= 1 && c.number <= total && c.versesCount > 0)
        c.number: c.versesCount,
  };
  final bool useCounts =
      counts.length == total && counts.values.toSet().length >= 4;

  final List<String> allNumbers = <String>[
    for (int n = 1; n <= total; n++) toBnDigits('$n'),
  ];
  final List<String> allCounts = counts.values
      .toSet()
      .map((int v) => toBnDigits('$v'))
      .toList();

  final List<int> order = List<int>.generate(total, (int i) => i + 1)
    ..shuffle(random);
  final int take = count < 1 ? 1 : (count > total ? total : count);

  final List<SurahQuestion> out = <SurahQuestion>[];
  for (int i = 0; i < take; i++) {
    final int n = order[i];
    final String name = kSurahNamesBn[n - 1];
    final int kind = random.nextInt(useCounts ? 3 : 2);
    if (kind == 0) {
      out.add(_make(ExploreStrings.qNameOf(n), name, kSurahNamesBn, random));
    } else if (kind == 1) {
      out.add(
        _make(ExploreStrings.qNumberOf(name), toBnDigits('$n'), allNumbers, random),
      );
    } else {
      out.add(
        _make(
          ExploreStrings.qVerseCount(name),
          toBnDigits('${counts[n]!}'),
          allCounts,
          random,
        ),
      );
    }
  }
  return out;
}

/// সঠিক উত্তরসহ ৪টি বিকল্প (বা কম, যদি ভুল উত্তরের ভাণ্ডার ছোট হয়) সাজায়।
SurahQuestion _make(
  String prompt,
  String correct,
  List<String> pool,
  Random random,
) {
  final List<String> wrong = pool
      .where((String s) => s != correct)
      .toSet()
      .toList()
    ..shuffle(random);
  final List<String> options = wrong.take(3).toList();
  final int at = random.nextInt(options.length + 1);
  options.insert(at, correct);
  return SurahQuestion(prompt: prompt, options: options, correctIndex: at);
}