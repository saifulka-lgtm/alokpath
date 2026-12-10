import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/explore/domain/surah_quiz.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// সূরা n-এর আয়াত সংখ্যা ধরা হয়েছে n + 3 (টেস্টের নকল সংখ্যা)।
List<Chapter> _fullChapters() => <Chapter>[
      for (int n = 1; n <= 114; n++)
        Chapter(number: n, nameBn: kSurahNamesBn[n - 1], versesCount: n + 3),
    ];

void main() {
  test('১০টি প্রশ্ন; প্রতিটিতে ৪টি আলাদা বিকল্প ও সঠিক উত্তরের সূচক ঠিক', () {
    for (int seed = 0; seed < 40; seed++) {
      final List<SurahQuestion> qs = buildSurahQuiz(
        chapters: _fullChapters(),
        random: Random(seed),
      );
      expect(qs.length, 10);
      for (final SurahQuestion q in qs) {
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
      }
    }
  });

  test('সঠিক উত্তরটি সত্যিই সঠিক (নাম, ক্রম ও আয়াত সংখ্যা)', () {
    int checked = 0;
    for (int seed = 0; seed < 60; seed++) {
      final List<SurahQuestion> qs = buildSurahQuiz(
        chapters: _fullChapters(),
        random: Random(seed),
      );
      for (final SurahQuestion q in qs) {
        final String answer = q.options[q.correctIndex];
        for (int n = 1; n <= 114; n++) {
          final String name = kSurahNamesBn[n - 1];
          if (q.prompt == ExploreStrings.qNameOf(n)) {
            expect(answer, name);
            checked++;
          } else if (q.prompt == ExploreStrings.qNumberOf(name)) {
            expect(answer, toBnDigits('$n'));
            checked++;
          } else if (q.prompt == ExploreStrings.qVerseCount(name)) {
            expect(answer, toBnDigits('${n + 3}'));
            checked++;
          }
        }
      }
    }
    expect(checked, 600);
  });

  test('আসল সূরা-তালিকা না থাকলে আয়াত সংখ্যার প্রশ্ন আসে না', () {
    const List<Chapter> few = <Chapter>[
      Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
      Chapter(number: 112, nameBn: 'আল-ইখলাস', versesCount: 4),
    ];
    for (int seed = 0; seed < 40; seed++) {
      final List<SurahQuestion> qs = buildSurahQuiz(
        chapters: few,
        random: Random(seed),
      );
      expect(qs.length, 10);
      for (final SurahQuestion q in qs) {
        expect(q.options.length, 4);
        for (final String name in kSurahNamesBn) {
          expect(q.prompt == ExploreStrings.qVerseCount(name), isFalse);
        }
      }
    }
  });

  test('একই seed-এ একই প্রশ্ন; count মানা হয়', () {
    final List<SurahQuestion> a = buildSurahQuiz(
      chapters: _fullChapters(),
      random: Random(7),
      count: 5,
    );
    final List<SurahQuestion> b = buildSurahQuiz(
      chapters: _fullChapters(),
      random: Random(7),
      count: 5,
    );
    expect(a.length, 5);
    expect(
      a.map((SurahQuestion q) => q.prompt).toList(),
      b.map((SurahQuestion q) => q.prompt).toList(),
    );
  });
}