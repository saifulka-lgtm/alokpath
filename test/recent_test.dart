import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/explore/data/ayah_topics_data.dart';
import 'package:alokpath/features/explore/data/prophets_data.dart';
import 'package:alokpath/features/explore/data/shared_prefs_recent_store.dart';
import 'package:alokpath/features/explore/domain/recent_store.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';
import 'package:alokpath/features/explore/presentation/explore_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/l10n/explore_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('বিষয় ও নবীর আইডি মিলিয়ে একটিও দ্বিতীয়বার নেই', () {
    final List<String> ids = <String>[
      for (final RefTopic t in kAyahTopics) t.id,
      for (final RefTopic t in kProphets) t.id,
    ];
    expect(ids.toSet().length, ids.length);
  });

  test('pushRecent: নতুনটি সামনে, পুরোনোটি সরে আসে, সর্বোচ্চ ৫টি', () {
    List<String> r = <String>[];
    for (final String id in <String>['a', 'b', 'c', 'd', 'e', 'f']) {
      r = pushRecent(r, id);
    }
    expect(r, <String>['f', 'e', 'd', 'c', 'b']);
    r = pushRecent(r, 'c');
    expect(r, <String>['c', 'f', 'e', 'd', 'b']);
  });

  test('মেমরি ও SharedPrefs স্টোর: যোগ করলে সামনে আসে, নতুন স্টোরেও থাকে', () async {
    final MemoryRecentStore m = MemoryRecentStore();
    await m.add('x');
    await m.add('y');
    expect(await m.load(), <String>['y', 'x']);

    await SharedPrefsRecentStore().add('x');
    await SharedPrefsRecentStore().add('y');
    expect(await SharedPrefsRecentStore().load(), <String>['y', 'x']);
  });

  testWidgets('দেখা বিষয় "সম্প্রতি দেখেছেন"-এ আসে, নতুনটি ওপরে',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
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
    expect(find.text(ExploreStrings.recentTitle), findsNothing);

    await tester.tap(find.byKey(const Key('explore-topics')));
    await settle(tester);

    await tester.tap(find.byKey(const Key('topic-sabr')));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);

    await tester.tap(find.byKey(const Key('topic-shukr')));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);

    await tester.pageBack();
    await settle(tester);

    expect(find.text(ExploreStrings.recentTitle), findsOneWidget);
    final Finder sabr = find.byKey(const Key('recent-sabr'));
    final Finder shukr = find.byKey(const Key('recent-shukr'));
    expect(sabr, findsOneWidget);
    expect(shukr, findsOneWidget);
    expect(
      tester.getTopLeft(shukr).dy,
      lessThan(tester.getTopLeft(sabr).dy),
    );
  });
}