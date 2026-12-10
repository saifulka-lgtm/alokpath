import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer_log/data/shared_prefs_prayer_log_store.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/prayer_log/presentation/prayer_log_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices servicesWith(PrayerLogStore store) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      prayerLog: store,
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
          child: PrayerLogScreen(now: () => DateTime(2026, 10, 31)),
        ),
      ),
    );
    await settle(tester);
  }

  test('dateKey: মাস ও দিন ২ অঙ্কে', () {
    expect(dateKey(DateTime(2026, 3, 5)), '2026-03-05');
    expect(dateKey(DateTime(2026, 12, 25)), '2026-12-25');
  });

  test('lastDays: মাসের সীমা পার হয়ে পেছনে যায়', () {
    final List<String> keys =
        lastDays(DateTime(2026, 3, 2), 4).map(dateKey).toList();
    expect(keys, <String>['2026-03-02', '2026-03-01', '2026-02-28', '2026-02-27']);
  });

  test('মেমরি সংরক্ষণ: চালু ও বন্ধ', () async {
    final MemoryPrayerLogStore store = MemoryPrayerLogStore();
    expect(await store.toggle('2026-10-31', Salah.fajr), isTrue);
    expect(await store.load('2026-10-31'), <Salah>{Salah.fajr});
    expect(await store.toggle('2026-10-31', Salah.fajr), isFalse);
    expect(await store.load('2026-10-31'), isEmpty);
  });

  test('SharedPrefs: সংরক্ষণ হয়; ভুল মান বাদ পড়ে', () async {
    final SharedPrefsPrayerLogStore store = SharedPrefsPrayerLogStore();
    expect(await store.toggle('2026-10-31', Salah.isha), isTrue);
    expect(await store.load('2026-10-31'), <Salah>{Salah.isha});
    expect(await store.toggle('2026-10-31', Salah.isha), isFalse);
    expect(await store.load('2026-10-31'), isEmpty);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'prayer_log_2026-10-31': <String>['x', '9', '2'],
    });
    expect(
      await SharedPrefsPrayerLogStore().load('2026-10-31'),
      <Salah>{Salah.asr},
    );
  });

  testWidgets('৭টি দিনের কার্ড দেখায়; শুরুতে সব ০/৫', (WidgetTester tester) async {
    await pumpScreen(tester, servicesWith(MemoryPrayerLogStore()));

    expect(find.text('০/৫'), findsNWidgets(7));
    expect(find.textContaining('০/৩৫'), findsOneWidget);
  });

  testWidgets('ফজরে টিক দিলে সংখ্যা ও মোট বাড়ে এবং সংরক্ষিত হয়', (WidgetTester tester) async {
    final MemoryPrayerLogStore store = MemoryPrayerLogStore();
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('salah-2026-10-31-0')));
    await settle(tester);

    expect(find.text('১/৫'), findsOneWidget);
    expect(find.textContaining('১/৩৫'), findsOneWidget);
    expect(
      tester.widget<FilterChip>(find.byKey(const Key('salah-2026-10-31-0'))).selected,
      isTrue,
    );
    expect(await store.load('2026-10-31'), <Salah>{Salah.fajr});
  });

  testWidgets('আগের দিনের হিসাবও রাখা যায়', (WidgetTester tester) async {
    final MemoryPrayerLogStore store = MemoryPrayerLogStore();
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('salah-2026-10-30-4')));
    await settle(tester);

    expect(await store.load('2026-10-30'), <Salah>{Salah.isha});
    expect(find.textContaining('১/৩৫'), findsOneWidget);
  });
}