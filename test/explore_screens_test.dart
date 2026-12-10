import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/explore/data/ayah_topics_data.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';
import 'package:alokpath/features/explore/presentation/explore_screen.dart';
import 'package:alokpath/features/explore/presentation/ref_topic_detail_screen.dart';
import 'package:alokpath/features/explore/presentation/surah_quiz_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/explore_strings.dart';

import 'test_helpers.dart';

/// নকল কুরআন-উৎস: ১১৪টি সূরা, প্রতিটিতে ৩০০টি আয়াত।
class _FakeQuran implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => <Chapter>[
        for (int n = 1; n <= 114; n++)
          Chapter(number: n, nameBn: kSurahNamesBn[n - 1], versesCount: (n % 10) + 3),
      ];

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    return List<Verse>.generate(
      300,
      (int i) => Verse(
        key: '$chapterNumber:${i + 1}',
        arabic: 'আরবি-$chapterNumber:${i + 1}',
        translation: 'অনুবাদ-$chapterNumber:${i + 1}',
      ),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> pump(WidgetTester tester, Widget home, QuranSource source) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: home,
      ),
    );
    await settle(tester);
  }

  testWidgets('"আরও জানুন" পাতায় চারটি বিষয় আছে', (WidgetTester tester) async {
    await pump(tester, const ExploreScreen(), _FakeQuran());
    expect(find.byKey(const Key('explore-quiz')), findsOneWidget);
    expect(find.byKey(const Key('explore-topics')), findsOneWidget);
    expect(find.byKey(const Key('explore-prophets')), findsOneWidget);
    expect(find.byKey(const Key('explore-names')), findsOneWidget);
  });

  testWidgets('৯৯ নামের পাতা খোলে ও প্রথম নাম দেখায়', (WidgetTester tester) async {
    await pump(tester, const ExploreScreen(), _FakeQuran());
    await tester.tap(find.byKey(const Key('explore-names')));
    await settle(tester);
    expect(find.text('আর-রহমান'), findsOneWidget);
    expect(find.text('الرحمن'), findsOneWidget);
    expect(find.text(ExploreStrings.pendingBanner), findsOneWidget);
  });

  testWidgets('বিষয় খুললে তার আয়াতের আরবি ও অনুবাদ দেখায়', (WidgetTester tester) async {
    await pump(tester, const ExploreScreen(), _FakeQuran());
    await tester.tap(find.byKey(const Key('explore-topics')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('topic-sabr')));
    await settle(tester);

    expect(find.text('আরবি-2:153'), findsOneWidget);
    expect(find.text('অনুবাদ-39:10'), findsOneWidget);
    expect(find.byKey(const Key('ref-copy-2:153')), findsOneWidget);
  });

  testWidgets('নবীর পাতায় তাঁর আয়াত দেখায়', (WidgetTester tester) async {
    await pump(tester, const ExploreScreen(), _FakeQuran());
    await tester.tap(find.byKey(const Key('explore-prophets')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('topic-adam')));
    await settle(tester);
    expect(find.text('আরবি-2:31'), findsOneWidget);
  });

  testWidgets('নমুনা কুরআন-ডেটায় আয়াতের জায়গায় "ডাউনলোড হয়নি" বার্তা আসে',
      (WidgetTester tester) async {
    final RefTopic first = kAyahTopics.first;
    await pump(
      tester,
      RefTopicDetailScreen(topic: first),
      const SampleQuranSource(),
    );
    expect(find.text(AppStrings.verseNotDownloaded), findsWidgets);
  });

  testWidgets('কুইজ: ১০টি প্রশ্নের উত্তর দিয়ে ফল দেখা ও আবার শুরু করা যায়',
      (WidgetTester tester) async {
    await pump(tester, SurahQuizScreen(random: Random(3)), _FakeQuran());

    for (int i = 0; i < 10; i++) {
      expect(find.byKey(const Key('quiz-prompt')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quiz-option-0')));
      await settle(tester);
      expect(find.byKey(const Key('quiz-feedback')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quiz-next')));
      await settle(tester);
    }

    expect(find.byKey(const Key('quiz-result')), findsOneWidget);
    expect(find.textContaining('/'), findsWidgets);

    await tester.tap(find.byKey(const Key('quiz-restart')));
    await settle(tester);
    expect(find.byKey(const Key('quiz-prompt')), findsOneWidget);
  });
}