import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/fast_log/data/shared_prefs_fast_log_store.dart';
import 'package:alokpath/features/fast_log/domain/fast_log.dart';
import 'package:alokpath/features/fast_log/presentation/fast_log_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices servicesWith(FastLogStore store) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      fastLog: store,
    );
  }

  Future<void> pumpScreen(WidgetTester tester, AppServices s) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          services: s,
          child: FastLogScreen(now: () => DateTime(2026, 10, 31)),
        ),
      ),
    );
    await settle(tester);
  }

  String textOf(WidgetTester tester, String key) {
    return tester.widget<Text>(find.byKey(Key(key))).data!;
  }

  test('মেমরি সংরক্ষণ: চালু ও বন্ধ', () async {
    final MemoryFastLogStore store = MemoryFastLogStore();
    expect(await store.toggle('2026-10-31'), isTrue);
    expect(await store.load(), <String>{'2026-10-31'});
    expect(await store.toggle('2026-10-31'), isFalse);
    expect(await store.load(), isEmpty);
  });

  test('SharedPrefs: সংরক্ষণ হয়; ভুল মান বাদ পড়ে', () async {
    final SharedPrefsFastLogStore store = SharedPrefsFastLogStore();
    expect(await store.toggle('2026-10-30'), isTrue);
    expect(await store.toggle('2026-10-29'), isTrue);
    expect(await store.load(), <String>{'2026-10-29', '2026-10-30'});
    expect(await store.toggle('2026-10-30'), isFalse);
    expect(await store.load(), <String>{'2026-10-29'});

    SharedPreferences.setMockInitialValues(<String, Object>{
      'fast_days': <String>['abc', '2026-10-31', '31-10-2026'],
    });
    expect(await SharedPrefsFastLogStore().load(), <String>{'2026-10-31'});
  });

  testWidgets('শুরুতে গত ৩০ দিনে ০ ও মোট ০ দেখায়', (WidgetTester tester) async {
    await pumpScreen(tester, servicesWith(MemoryFastLogStore()));

    expect(textOf(tester, 'fast-recent'), 'গত ৩০ দিনে: ০');
    expect(textOf(tester, 'fast-total'), 'মোট চিহ্নিত দিন: ০');
  });

  testWidgets('আজ টিক দিলে সংখ্যা বাড়ে ও সংরক্ষিত হয়; আবার চাপলে কমে', (WidgetTester tester) async {
    final MemoryFastLogStore store = MemoryFastLogStore();
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('fast-2026-10-31')));
    await settle(tester);
    expect(textOf(tester, 'fast-recent'), 'গত ৩০ দিনে: ১');
    expect(textOf(tester, 'fast-total'), 'মোট চিহ্নিত দিন: ১');
    expect(await store.load(), <String>{'2026-10-31'});

    await tester.tap(find.byKey(const Key('fast-2026-10-31')));
    await settle(tester);
    expect(textOf(tester, 'fast-recent'), 'গত ৩০ দিনে: ০');
    expect(await store.load(), isEmpty);
  });

  testWidgets('৩০ দিনের বাইরের দিন "মোট"-এ গোনা হয় কিন্তু "গত ৩০ দিনে"-তে নয়', (WidgetTester tester) async {
    final MemoryFastLogStore store = MemoryFastLogStore();
    await store.toggle('2026-01-05');
    await pumpScreen(tester, servicesWith(store));

    expect(textOf(tester, 'fast-recent'), 'গত ৩০ দিনে: ০');
    expect(textOf(tester, 'fast-total'), 'মোট চিহ্নিত দিন: ১');
  });
}