import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/features/learn/domain/harakat.dart';
import 'package:alokpath/features/learn/domain/quiz.dart';
import 'package:alokpath/features/learn/presentation/harakat_screen.dart';
import 'package:alokpath/features/learn/presentation/learn_home_screen.dart';
import 'package:alokpath/features/learn/presentation/letters_screen.dart';
import 'package:alokpath/features/learn/presentation/quiz_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';

import 'test_helpers.dart';

void bigView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('শেখার তথ্য', () {
    test('২৯টি হরফ; আইডি, চিহ্ন ও নাম অনন্য', () {
      expect(kArabicLetters.length, 29);
      expect(kArabicLetters.map((ArabicLetter l) => l.id).toSet().length, 29);
      expect(kArabicLetters.map((ArabicLetter l) => l.char).toSet().length, 29);
      expect(kArabicLetters.map((ArabicLetter l) => l.nameBn).toSet().length, 29);
      for (final ArabicLetter l in kArabicLetters) {
        expect(l.char.runes.length, 1, reason: l.id);
      }
    });

    test('হরফের রূপ: জোড়া লাগা ও না-লাগা', () {
      final ArabicLetter ba = kArabicLetters.firstWhere((ArabicLetter l) => l.id == 'ba');
      expect(ba.joinsNext, isTrue);
      expect(ba.initial, '\u0628\u200D');
      expect(ba.medial, '\u200D\u0628\u200D');
      expect(ba.finalForm, '\u200D\u0628');

      final ArabicLetter alif =
          kArabicLetters.firstWhere((ArabicLetter l) => l.id == 'alif');
      expect(alif.joinsNext, isFalse);
      expect(alif.initial, alif.char);

      final int nonJoiners =
          kArabicLetters.where((ArabicLetter l) => !l.joinsNext).length;
      expect(nonJoiners, 7); // ا د ذ ر ز و ء
    });

    test('হরকত: আইডি ও নাম অনন্য, প্রতিটি একটি চিহ্ন', () {
      expect(kHarakat.map((Harakah h) => h.id).toSet().length, kHarakat.length);
      expect(kHarakat.map((Harakah h) => h.nameBn).toSet().length, kHarakat.length);
      for (final Harakah h in kHarakat) {
        expect(h.mark.runes.length, 1, reason: h.id);
        expect(h.sample, '\u0628${h.mark}', reason: h.id);
      }
    });

    test('অনুশীলনের প্রশ্ন: ঠিক উত্তর আছে, বিকল্প অনন্য', () {
      for (int seed = 0; seed < 5; seed++) {
        final List<QuizQuestion> qs = buildQuiz(random: Random(seed));
        expect(qs.length, 10);
        for (final QuizQuestion q in qs) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));

          final String answer = q.options[q.correctIndex];
          if (q.prompt == LearnStrings.quizLetterPrompt) {
            final ArabicLetter l =
                kArabicLetters.firstWhere((ArabicLetter x) => x.char == q.glyph);
            expect(answer, l.nameBn);
          } else {
            final Harakah h =
                kHarakat.firstWhere((Harakah x) => x.sample == q.glyph);
            expect(answer, h.nameBn);
          }
        }
      }
    });
  });

  testWidgets('"আরও" থেকে "কুরআন শেখা" খোলে, তিনটি অংশ ও সতর্কতা দেখায়',
      (WidgetTester tester) async {
    bigView(tester);
    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);
    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(LearnStrings.title));
    await settle(tester);

    expect(find.byType(LearnHomeScreen), findsOneWidget);
    expect(find.text(LearnStrings.reviewBanner), findsOneWidget);
    expect(find.text(LearnStrings.audioNote), findsOneWidget);
    expect(find.text(LearnStrings.lettersTitle), findsOneWidget);
    expect(find.text(LearnStrings.harakatTitle), findsOneWidget);
    expect(find.text(LearnStrings.quizTitle), findsOneWidget);

    await tester.tap(find.text(LearnStrings.lettersTitle));
    await settle(tester);
    expect(find.byType(LettersScreen), findsOneWidget);
  });

  testWidgets('জোড়া-লাগা হরফে চাপলে চার রূপ দেখায়', (WidgetTester tester) async {
    bigView(tester);
    await tester.pumpWidget(const MaterialApp(home: LettersScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('\u0628'));
    await tester.pumpAndSettle();

    expect(find.text(LearnStrings.formIsolated), findsOneWidget);
    expect(find.text(LearnStrings.formInitial), findsOneWidget);
    expect(find.text(LearnStrings.formMedial), findsOneWidget);
    expect(find.text(LearnStrings.formFinal), findsOneWidget);
    expect(find.text(LearnStrings.noJoinNote), findsNothing);
  });

  testWidgets('জোড়া-না-লাগা হরফে (আলিফ) শুরু-মাঝের রূপ থাকে না', (WidgetTester tester) async {
    bigView(tester);
    await tester.pumpWidget(const MaterialApp(home: LettersScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('\u0627'));
    await tester.pumpAndSettle();

    expect(find.text(LearnStrings.formInitial), findsNothing);
    expect(find.text(LearnStrings.formMedial), findsNothing);
    expect(find.text(LearnStrings.formFinal), findsOneWidget);
    expect(find.text(LearnStrings.noJoinNote), findsOneWidget);
  });

  testWidgets('হরকতের পাতায় সব চিহ্নের নাম দেখায়', (WidgetTester tester) async {
    bigView(tester);
    await tester.pumpWidget(const MaterialApp(home: HarakatScreen()));
    await tester.pumpAndSettle();

    expect(find.text(LearnStrings.harakatIntro), findsOneWidget);
    expect(find.text(kHarakat.first.nameBn), findsOneWidget);
    expect(find.text(kHarakat[1].nameBn), findsOneWidget);
  });

  testWidgets('অনুশীলন: ঠিক ও ভুল উত্তর, স্কোর ও আবার চেষ্টা', (WidgetTester tester) async {
    bigView(tester);
    const List<QuizQuestion> qs = <QuizQuestion>[
      QuizQuestion(
        prompt: 'প্রশ্ন-ক',
        glyph: '\u0628',
        options: <String>['অ১', 'অ২', 'অ৩', 'অ৪'],
        correctIndex: 1,
      ),
      QuizQuestion(
        prompt: 'প্রশ্ন-খ',
        glyph: '\u062A',
        options: <String>['ব১', 'ব২', 'ব৩', 'ব৪'],
        correctIndex: 0,
      ),
    ];

    await tester.pumpWidget(const MaterialApp(home: QuizScreen(questions: qs)));
    await tester.pumpAndSettle();

    // প্রথম প্রশ্নে ঠিক উত্তর।
    expect(find.text('প্রশ্ন-ক'), findsOneWidget);
    await tester.tap(find.text('অ২'));
    await tester.pumpAndSettle();
    expect(find.text(LearnStrings.correct), findsOneWidget);
    await tester.tap(find.text(LearnStrings.next));
    await tester.pumpAndSettle();

    // দ্বিতীয় প্রশ্নে ভুল উত্তর।
    expect(find.text('প্রশ্ন-খ'), findsOneWidget);
    await tester.tap(find.text('ব৩'));
    await tester.pumpAndSettle();
    expect(find.text('${LearnStrings.wrongPrefix} ব১'), findsOneWidget);
    await tester.tap(find.text(LearnStrings.finish));
    await tester.pumpAndSettle();

    expect(
      find.text(LearnStrings.score(toBnDigits('1'), toBnDigits('2'))),
      findsOneWidget,
    );

    await tester.tap(find.text(LearnStrings.again));
    await tester.pumpAndSettle();
    expect(find.text('প্রশ্ন-ক'), findsOneWidget);
  });
}