import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/explore/data/shared_prefs_quiz_store.dart';
import 'package:alokpath/features/explore/domain/quiz_store.dart';
import 'package:alokpath/features/explore/domain/surah_quiz.dart';
import 'package:alokpath/features/explore/presentation/surah_quiz_screen.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/l10n/explore_strings.dart';

import 'test_helpers.dart';

class _FakeQuran implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => <Chapter>[
        for (int n = 1; n <= 114; n++)
          Chapter(number: n, nameBn: kSurahNamesBn[n - 1], versesCount: (n % 10) + 3),
      ];

  @override
  Future<List<Verse>> verses(int chapterNumber) async => const <Verse>[];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('মেমরি স্টোর: শুরুতে ০; শুধু বেশি স্কোরই সেরা হয়', () async {
    final MemoryQuizStore s = MemoryQuizStore();
    expect(await s.best(), 0);
    await s.saveBest(4);
    expect(await s.best(), 4);
    await s.saveBest(2);
    expect(await s.best(), 4);
    await s.saveBest(7);
    expect(await s.best(), 7);
  });

  test('SharedPrefs স্টোর: শুরুতে ০; নতুন স্টোরেও সেরা থাকে; কম স্কোর বদলায় না', () async {
    expect(await SharedPrefsQuizStore().best(), 0);
    await SharedPrefsQuizStore().saveBest(5);
    expect(await SharedPrefsQuizStore().best(), 5);
    await SharedPrefsQuizStore().saveBest(3);
    expect(await SharedPrefsQuizStore().best(), 5);
  });

  testWidgets('কুইজ শেষে নতুন সেরা স্কোর রাখে; পরের খেলায় কম হলে সেরা অপরিবর্তিত',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final MemoryQuizStore store = MemoryQuizStore();
    final AppServices services = AppServices(
      quranSource: _FakeQuran(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      quiz: store,
    );

    // একই seed-এ পর্দা যে প্রশ্ন বানাবে, সেগুলো আগেই বানিয়ে সঠিক উত্তর জেনে নিই।
    final List<SurahQuestion> expected = buildSurahQuiz(
      chapters: await _FakeQuran().chapters(),
      random: Random(3),
    );

    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: SurahQuizScreen(random: Random(3)),
      ),
    );
    await settle(tester);

    for (int i = 0; i < 10; i++) {
      await tester.tap(find.byKey(Key('quiz-option-${expected[i].correctIndex}')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('quiz-next')));
      await settle(tester);
    }

    expect(find.text(ExploreStrings.score(10, 10)), findsOneWidget);
    expect(find.byKey(const Key('quiz-new-best')), findsOneWidget);
    expect(await store.best(), 10);

    // দ্বিতীয় খেলা: সবসময় প্রথম বিকল্প বেছে নিই; সেরা ১০-ই থাকবে।
    await tester.tap(find.byKey(const Key('quiz-restart')));
    await settle(tester);
    for (int i = 0; i < 10; i++) {
      await tester.tap(find.byKey(const Key('quiz-option-0')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('quiz-next')));
      await settle(tester);
    }

    expect(find.byKey(const Key('quiz-new-best')), findsNothing);
    expect(find.text(ExploreStrings.bestScore(10, 10)), findsOneWidget);
    expect(await store.best(), 10);
  });
}