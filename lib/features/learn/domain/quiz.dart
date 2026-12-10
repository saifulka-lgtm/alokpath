import 'dart:math';

import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/features/learn/domain/harakat.dart';
import 'package:alokpath/l10n/learn_strings.dart';

/// একটি বহুনির্বাচনী প্রশ্ন।
class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.glyph,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;

  /// বড় করে দেখানো হরফ বা চিহ্ন।
  final String glyph;
  final List<String> options;
  final int correctIndex;
}

QuizQuestion _make({
  required String prompt,
  required String glyph,
  required String correct,
  required List<String> pool,
  required Random rnd,
}) {
  final List<String> others = pool.where((String n) => n != correct).toList()
    ..shuffle(rnd);
  final List<String> options = <String>[correct, ...others.take(3)]..shuffle(rnd);
  return QuizQuestion(
    prompt: prompt,
    glyph: glyph,
    options: options,
    correctIndex: options.indexOf(correct),
  );
}

/// [count]টি প্রশ্ন বানায়: জোড় নম্বরে হরফ চেনা, বিজোড় নম্বরে হরকত চেনা।
List<QuizQuestion> buildQuiz({Random? random, int count = 10}) {
  final Random rnd = random ?? Random();
  final List<ArabicLetter> letters = List<ArabicLetter>.of(kArabicLetters)
    ..shuffle(rnd);
  final List<Harakah> marks = List<Harakah>.of(kHarakat)..shuffle(rnd);
  final List<String> letterNames =
      kArabicLetters.map((ArabicLetter l) => l.nameBn).toList();
  final List<String> markNames = kHarakat.map((Harakah h) => h.nameBn).toList();

  final List<QuizQuestion> out = <QuizQuestion>[];
  int li = 0;
  int mi = 0;
  for (int i = 0; i < count; i++) {
    if (i.isEven) {
      final ArabicLetter l = letters[li++ % letters.length];
      out.add(_make(
        prompt: LearnStrings.quizLetterPrompt,
        glyph: l.char,
        correct: l.nameBn,
        pool: letterNames,
        rnd: rnd,
      ));
    } else {
      final Harakah h = marks[mi++ % marks.length];
      out.add(_make(
        prompt: LearnStrings.quizMarkPrompt,
        glyph: h.sample,
        correct: h.nameBn,
        pool: markNames,
        rnd: rnd,
      ));
    }
  }
  return out;
}