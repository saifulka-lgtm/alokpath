import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/explore/data/ayah_topics_data.dart';
import 'package:alokpath/features/explore/data/prophets_data.dart';
import 'package:alokpath/features/explore/data/reading_lists_data.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';
import 'package:alokpath/features/explore/presentation/explore_screen.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';

import 'test_helpers.dart';

/// নকল কুরআন-উৎস: ১১৪টি সূরা, প্রতিটিতে ৩০০টি আয়াত।
class _FakeQuran implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => <Chapter>[
        for (int n = 1; n <= 114; n++)
          Chapter(number: n, nameBn: kSurahNamesBn[n - 1], versesCount: 10),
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

RefTopic _list(String id) => kReadingLists.firstWhere((RefTopic t) => t.id == id);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('পাঠের তালিকা: নাম অনন্য, চাবি বৈধ, তালিকার ভেতরে পুনরাবৃত্তি নেই', () {
    final List<RefTopic> all = <RefTopic>[
      ...kAyahTopics,
      ...kProphets,
      ...kReadingLists,
    ];
    expect(all.map((RefTopic t) => t.id).toSet().length, all.length);

    for (final RefTopic t in kReadingLists) {
      expect(RegExp(r'^[a-z0-9]+$').hasMatch(t.id), isTrue, reason: t.id);
      expect(t.titleBn.trim(), isNotEmpty);
      expect(t.verseKeys, isNotEmpty);
      expect(t.verseKeys.toSet().length, t.verseKeys.length, reason: t.id);
      for (final String k in t.verseKeys) {
        expect(isValidVerseKey(k), isTrue, reason: '${t.id}: $k');
      }
    }
  });

  test('পাঠের তালিকা: আয়াত-সংখ্যা ও সূরার সীমা ঠিক আছে', () {
    const Map<String, int> expected = <String, int>{
      'fatiha': 7,
      'kursi': 1,
      'baqarahend': 2,
      'threequls': 15,
      'asrkawthar': 6,
      'kahfstart': 10,
      'kahfend': 10,
      'mulk': 30,
      'quranduas': 15,
    };
    expect(kReadingLists.length, expected.length);
    expected.forEach((String id, int count) {
      expect(_list(id).verseKeys.length, count, reason: id);
    });

    // প্রতিটি সূরায় আয়াত-সংখ্যার সীমা (সূরার মোট আয়াত)।
    const Map<int, int> maxVerse = <int, int>{
      1: 7,
      2: 286,
      3: 200,
      7: 206,
      14: 52,
      18: 110,
      20: 135,
      21: 112,
      23: 118,
      25: 77,
      67: 30,
      103: 3,
      108: 3,
      112: 4,
      113: 5,
      114: 6,
    };
    for (final RefTopic t in kReadingLists) {
      for (final String k in t.verseKeys) {
        final List<String> p = k.split(':');
        final int surah = int.parse(p[0]);
        final int verse = int.parse(p[1]);
        expect(maxVerse.containsKey(surah), isTrue, reason: '${t.id}: $k');
        expect(verse >= 1 && verse <= maxVerse[surah]!, isTrue, reason: '${t.id}: $k');
      }
    }
  });

  Future<AppServices> pumpExplore(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppServices services = AppServices(
      quranSource: _FakeQuran(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: const ExploreScreen(),
      ),
    );
    await settle(tester);
    return services;
  }

  testWidgets('"পাঠের তালিকা" খুললে তালিকা ও আয়াতুল কুরসির আয়াত দেখায়',
      (WidgetTester tester) async {
    await pumpExplore(tester);
    expect(find.byKey(const Key('explore-reading')), findsOneWidget);

    await tester.tap(find.byKey(const Key('explore-reading')));
    await settle(tester);
    expect(find.byKey(const Key('topic-kursi')), findsOneWidget);
    expect(find.byKey(const Key('topic-quranduas')), findsOneWidget);

    await tester.tap(find.byKey(const Key('topic-kursi')));
    await settle(tester);
    expect(find.text('আরবি-2:255'), findsOneWidget);
    expect(find.byKey(const Key('ref-copy-2:255')), findsOneWidget);
  });

  testWidgets('দেখা পাঠের তালিকা "সম্প্রতি দেখেছেন"-এ আসে', (WidgetTester tester) async {
    await pumpExplore(tester);
    expect(find.byKey(const Key('recent-kursi')), findsNothing);

    await tester.tap(find.byKey(const Key('explore-reading')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('topic-kursi')));
    await settle(tester);

    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);

    expect(find.byKey(const Key('recent-kursi')), findsOneWidget);
  });
}