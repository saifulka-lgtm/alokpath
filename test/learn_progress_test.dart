import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/learn/data/shared_prefs_learn_progress_store.dart';
import 'package:alokpath/features/learn/domain/learn_progress.dart';
import 'package:alokpath/features/learn/domain/quiz.dart';
import 'package:alokpath/features/learn/presentation/quiz_screen.dart';
import 'package:alokpath/l10n/learn_progress_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('প্রথম ফল সর্বোচ্চ হয় ও চেষ্টা ১ হয়', () {
    final QuizRecord r = mergeResult(const QuizRecord(), 6, 10);
    expect(r.bestScore, 6);
    expect(r.bestTotal, 10);
    expect(r.attempts, 1);
    expect(r.hasBest, isTrue);
  });

  test('ভালো ফল সর্বোচ্চ বদলায়', () {
    final QuizRecord r1 = mergeResult(const QuizRecord(), 6, 10);
    final QuizRecord r2 = mergeResult(r1, 8, 10);
    expect(r2.bestScore, 8);
    expect(r2.attempts, 2);
  });

  test('খারাপ ফল সর্বোচ্চ বদলায় না, কিন্তু চেষ্টা বাড়ে', () {
    final QuizRecord r1 = mergeResult(const QuizRecord(), 9, 10);
    final QuizRecord r2 = mergeResult(r1, 4, 10);
    expect(r2.bestScore, 9);
    expect(r2.attempts, 2);
  });

  test('ভুল স্কোর দিলে ত্রুটি', () {
    expect(() => mergeResult(const QuizRecord(), 11, 10), throwsArgumentError);
    expect(() => mergeResult(const QuizRecord(), -1, 10), throwsArgumentError);
    expect(() => mergeResult(const QuizRecord(), 0, 0), throwsArgumentError);
  });

  test('মেমরি-সংরক্ষণ ফল মনে রাখে', () async {
    final MemoryLearnProgressStore store = MemoryLearnProgressStore();
    expect((await store.load()).hasBest, isFalse);
    await store.recordResult(score: 7, total: 10);
    final QuizRecord r = await store.load();
    expect(r.bestScore, 7);
    expect(r.attempts, 1);
  });

  test('ফোনে-সংরক্ষণ নতুন সংরক্ষণ-বস্তুতেও ফল ফেরত দেয়', () async {
    await SharedPrefsLearnProgressStore().recordResult(score: 5, total: 10);
    await SharedPrefsLearnProgressStore().recordResult(score: 8, total: 10);
    final QuizRecord r = await SharedPrefsLearnProgressStore().load();
    expect(r.bestScore, 8);
    expect(r.bestTotal, 10);
    expect(r.attempts, 2);
  });

  testWidgets('কুইজ শেষে সর্বোচ্চ স্কোর দেখায় ও সংরক্ষণ করে',
      (WidgetTester tester) async {
    final AppServices services = makeServices();
    const List<QuizQuestion> questions = <QuizQuestion>[
      QuizQuestion(
        prompt: 'প্রশ্ন-এক',
        glyph: 'ا',
        options: <String>['সঠিক-ক', 'ভুল-খ'],
        correctIndex: 0,
      ),
      QuizQuestion(
        prompt: 'প্রশ্ন-দুই',
        glyph: 'ب',
        options: <String>['সঠিক-গ', 'ভুল-ঘ'],
        correctIndex: 0,
      ),
    ];

    await tester.pumpWidget(
      AppScope(
        services: services,
        child: const MaterialApp(home: QuizScreen(questions: questions)),
      ),
    );
    await settle(tester);

    await tester.tap(find.text('সঠিক-ক'));
    await settle(tester);
    await tester.tap(find.text(LearnStrings.next));
    await settle(tester);
    await tester.tap(find.text('সঠিক-গ'));
    await settle(tester);
    await tester.tap(find.text(LearnStrings.finish));
    await settle(tester);

    expect(
      find.text(LearnProgressStrings.best('২', '২', '১')),
      findsOneWidget,
    );
    final QuizRecord saved = await services.learnProgress.load();
    expect(saved.bestScore, 2);
    expect(saved.attempts, 1);
  });
}