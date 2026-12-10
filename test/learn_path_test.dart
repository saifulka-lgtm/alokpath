import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/learn/data/shared_prefs_lesson_progress_store.dart';
import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/features/learn/domain/harakat.dart';
import 'package:alokpath/features/learn/domain/lesson.dart';
import 'package:alokpath/features/learn/domain/lesson_progress.dart';
import 'package:alokpath/features/learn/domain/lesson_quiz.dart';
import 'package:alokpath/features/learn/domain/quiz.dart';
import 'package:alokpath/features/learn/presentation/learn_path_screen.dart';
import 'package:alokpath/features/learn/presentation/lesson_screen.dart';
import 'package:alokpath/l10n/learn_path_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('পাঠগুলো ২৮ হরফ ও সব হরকত ঠিক একবার করে ঢাকে; আইডি অনন্য', () {
    expect(kLessons.map((Lesson l) => l.id).toSet().length, kLessons.length);

    final List<String> letterIds = <String>[
      for (final Lesson l in kLessons)
        if (l.kind == LessonKind.letters) ...l.itemIds,
    ];
    expect(letterIds.length, kArabicLetters.length);
    expect(
      letterIds.toSet(),
      kArabicLetters.map((ArabicLetter l) => l.id).toSet(),
    );

    final List<String> markIds = <String>[
      for (final Lesson l in kLessons)
        if (l.kind == LessonKind.harakat) ...l.itemIds,
    ];
    expect(markIds.length, kHarakat.length);
    expect(markIds.toSet(), kHarakat.map((Harakah h) => h.id).toSet());

    for (final Lesson l in kLessons) {
      expect(lessonSummaryBn(l), isNotEmpty, reason: l.id);
    }
  });

  test('পাঠের অনুশীলন: প্রতিটি আইটেমের জন্য একটি প্রশ্ন, ঠিক উত্তর আছে', () {
    for (final Lesson l in kLessons) {
      final List<QuizQuestion> qs = buildLessonQuiz(l, random: Random(1));
      expect(qs.length, l.itemIds.length, reason: l.id);

      final Set<String> names = l.kind == LessonKind.letters
          ? lessonLetters(l).map((ArabicLetter a) => a.nameBn).toSet()
          : lessonMarks(l).map((Harakah h) => h.nameBn).toSet();

      for (final QuizQuestion q in qs) {
        expect(q.options.length, 4, reason: l.id);
        expect(q.options.toSet().length, 4, reason: l.id);
        expect(names.contains(q.options[q.correctIndex]), isTrue, reason: l.id);
      }
    }
  });

  test('পাস-নিয়ম: ৮০% বা বেশি', () {
    expect(isPassing(4, 5), isTrue);
    expect(isPassing(3, 4), isFalse);
    expect(isPassing(4, 4), isTrue);
    expect(isPassing(1, 1), isTrue);
    expect(isPassing(0, 1), isFalse);
    expect(isPassing(0, 0), isFalse);
  });

  test('মেমরি-সংরক্ষণ সম্পন্ন পাঠ মনে রাখে', () async {
    final MemoryLessonProgressStore store = MemoryLessonProgressStore();
    expect(await store.loadCompleted(), isEmpty);
    await store.markCompleted('letters-1');
    await store.markCompleted('letters-1');
    expect(await store.loadCompleted(), <String>{'letters-1'});
  });

  test('ফোনে-সংরক্ষণ নতুন বস্তুতেও সম্পন্ন পাঠ ফেরত দেয়', () async {
    await SharedPrefsLessonProgressStore().markCompleted('letters-2');
    await SharedPrefsLessonProgressStore().markCompleted('harakat-1');
    final Set<String> done = await SharedPrefsLessonProgressStore().loadCompleted();
    expect(done, <String>{'letters-2', 'harakat-1'});
  });

  testWidgets('পাঠের তালিকা: সব পাঠ ও অগ্রগতি দেখায়; পাঠ খোলে',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppServices services = makeServices();
    await tester.pumpWidget(
      AppScope(
        services: services,
        child: const MaterialApp(home: LearnPathScreen()),
      ),
    );
    await settle(tester);

    for (final Lesson l in kLessons) {
      expect(find.text(l.titleBn), findsOneWidget, reason: l.id);
    }
    expect(
      find.text(
        LearnPathStrings.progress('০', toBnDigits('${kLessons.length}')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(kLessons.first.titleBn));
    await settle(tester);

    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text(kArabicLetters.first.nameBn), findsOneWidget);
  });

  testWidgets('পাঠের অনুশীলনে সব ঠিক হলে পাঠ সম্পন্ন হয় ও সংরক্ষিত হয়',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppServices services = makeServices();
    final Lesson lesson = kLessons.first;

    List<QuizQuestion> fixed(Lesson l) => <QuizQuestion>[
          for (int i = 0; i < l.itemIds.length; i++)
            QuizQuestion(
              prompt: 'প্রশ্ন-$i',
              glyph: 'ا',
              options: <String>['ঠিক-$i', 'ভুল-$i'],
              correctIndex: 0,
            ),
        ];

    await tester.pumpWidget(
      AppScope(
        services: services,
        child: MaterialApp(
          home: LessonScreen(lesson: lesson, questionBuilder: fixed),
        ),
      ),
    );
    await settle(tester);

    expect(find.text(LearnPathStrings.completed), findsNothing);

    await tester.tap(find.text(LearnPathStrings.practice));
    await settle(tester);

    for (int i = 0; i < lesson.itemIds.length; i++) {
      await tester.tap(find.text('ঠিক-$i'));
      await settle(tester);
      final bool last = i == lesson.itemIds.length - 1;
      await tester.tap(find.text(last ? LearnStrings.finish : LearnStrings.next));
      await settle(tester);
    }

    await tester.pageBack();
    await settle(tester);

    expect(find.text(LearnPathStrings.completed), findsOneWidget);
    expect(await services.lessonProgress.loadCompleted(), <String>{lesson.id});

    // পাঠের অনুশীলন সাধারণ "সর্বোচ্চ স্কোর" বদলায় না।
    expect((await services.learnProgress.load()).attempts, 0);
  });
}