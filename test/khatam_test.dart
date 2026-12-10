import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/khatam/data/shared_prefs_khatam_store.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/khatam/presentation/khatam_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices servicesWith(KhatamStore store) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      khatam: store,
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    AppServices s, {
    DateTime? now,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          services: s,
          child: KhatamScreen(now: () => now ?? DateTime(2026, 10, 31)),
        ),
      ),
    );
    await settle(tester);
  }

  String textOf(WidgetTester tester, String key) {
    return tester.widget<Text>(find.byKey(Key(key))).data!;
  }

  test('পরিকল্পনা: দিন গোনা ও আজকের লক্ষ্য', () {
    const KhatamPlan p30 = KhatamPlan(startKey: '2026-10-31', days: 30);
    expect(p30.dayNumber(DateTime(2026, 10, 31)), 1);
    expect(p30.dayNumber(DateTime(2026, 11, 2)), 3);
    expect(p30.dayNumber(DateTime(2026, 10, 1)), 1);
    expect(p30.dayNumber(DateTime(2027, 3, 1)), 30);
    expect(p30.targetByToday(DateTime(2026, 11, 2)), 3);
    expect(p30.isPastEnd(DateTime(2026, 11, 29)), isFalse);
    expect(p30.isPastEnd(DateTime(2027, 3, 1)), isTrue);

    const KhatamPlan p90 = KhatamPlan(startKey: '2026-10-31', days: 90);
    expect(p90.targetByToday(DateTime(2026, 10, 31)), 0);
    expect(p90.targetByToday(DateTime(2026, 11, 2)), 1);
    expect(p90.targetByToday(DateTime(2027, 1, 28)), 30);
  });

  test('safe: ভুল তথ্য বাদ, সংখ্যা সীমার মধ্যে', () {
    expect(KhatamPlan.safe('abc', 30, 0), isNull);
    expect(KhatamPlan.safe('2026-02-30', 30, 0), isNull);
    expect(KhatamPlan.safe('2026-10-31', 45, 0), isNull);
    expect(KhatamPlan.safe('2026-10-31', 30, 99)!.juzDone, 30);
    expect(KhatamPlan.safe('2026-10-31', 30, -4)!.juzDone, 0);
    const KhatamPlan p = KhatamPlan(startKey: '2026-10-31', days: 30);
    expect(p.withDone(31).juzDone, 30);
    expect(p.withDone(-1).juzDone, 0);
    expect(p.withDone(30).finished, isTrue);
  });

  test('মেমরি সংরক্ষণ: রাখা ও মোছা', () async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    expect(await store.load(), isNull);
    await store.save(const KhatamPlan(startKey: '2026-10-31', days: 60));
    expect((await store.load())!.days, 60);
    await store.clear();
    expect(await store.load(), isNull);
  });

  test('SharedPrefs: রাখা, ফেরত পাওয়া, ভুল মান বাদ', () async {
    final SharedPrefsKhatamStore store = SharedPrefsKhatamStore();
    expect(await store.load(), isNull);
    await store.save(
      const KhatamPlan(startKey: '2026-10-31', days: 90, juzDone: 7),
    );
    final KhatamPlan? back = await store.load();
    expect(back!.startKey, '2026-10-31');
    expect(back.days, 90);
    expect(back.juzDone, 7);
    await store.clear();
    expect(await store.load(), isNull);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'khatam_plan': 'x|y',
    });
    expect(await SharedPrefsKhatamStore().load(), isNull);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'khatam_plan': '2026-10-31|45|3',
    });
    expect(await SharedPrefsKhatamStore().load(), isNull);
  });

  testWidgets('পরিকল্পনা না থাকলে দিন বেছে নেওয়ার বোতাম দেখায়',
      (WidgetTester tester) async {
    await pumpScreen(tester, servicesWith(MemoryKhatamStore()));

    for (final int d in KhatamPlan.dayOptions) {
      expect(find.byKey(Key('khatam-days-$d')), findsOneWidget);
    }
    expect(find.byKey(const Key('khatam-done')), findsNothing);
  });

  testWidgets('৩০ দিন বেছে নিলে পরিকল্পনা শুরু ও সংরক্ষিত হয়',
      (WidgetTester tester) async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('khatam-days-30')));
    await settle(tester);

    expect(textOf(tester, 'khatam-day'), 'দিন ১ / ৩০');
    expect(textOf(tester, 'khatam-done'), 'পড়া হয়েছে: ০ / ৩০ পারা');
    expect(
      textOf(tester, 'khatam-status'),
      'আজ পর্যন্ত লক্ষ্য ১ পারা। আপনি ১ পারা পিছিয়ে আছেন — ধীরে ধীরে পুষিয়ে নিন।',
    );
    final KhatamPlan saved = (await store.load())!;
    expect(saved.startKey, '2026-10-31');
    expect(saved.days, 30);
  });

  testWidgets('+ ও − চাপলে সংখ্যা বদলায় ও সংরক্ষিত হয়',
      (WidgetTester tester) async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    await store.save(const KhatamPlan(startKey: '2026-10-31', days: 30));
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('khatam-plus')));
    await settle(tester);
    expect(textOf(tester, 'khatam-done'), 'পড়া হয়েছে: ১ / ৩০ পারা');
    expect(textOf(tester, 'khatam-status'), 'লক্ষ্যের সাথে ঠিক আছেন।');
    expect((await store.load())!.juzDone, 1);

    await tester.tap(find.byKey(const Key('khatam-minus')));
    await settle(tester);
    expect(textOf(tester, 'khatam-done'), 'পড়া হয়েছে: ০ / ৩০ পারা');
    expect((await store.load())!.juzDone, 0);
  });

  testWidgets('৩০ পারা হলে খতম সম্পূর্ণ দেখায় ও + বন্ধ হয়',
      (WidgetTester tester) async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    await store.save(
      const KhatamPlan(startKey: '2026-10-31', days: 30, juzDone: 30),
    );
    await pumpScreen(tester, servicesWith(store));

    expect(textOf(tester, 'khatam-status'), 'খতম সম্পূর্ণ হয়েছে।');
    expect(
      tester.widget<IconButton>(find.byKey(const Key('khatam-plus'))).onPressed,
      isNull,
    );
  });

  testWidgets('সময় পার হয়ে গেলে সেই বার্তা দেখায়', (WidgetTester tester) async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    await store.save(
      const KhatamPlan(startKey: '2026-09-01', days: 30, juzDone: 5),
    );
    await pumpScreen(tester, servicesWith(store));

    expect(
      textOf(tester, 'khatam-status'),
      'নির্ধারিত সময় পার হয়ে গেছে। চাইলে চালিয়ে যান, বা নতুন করে শুরু করুন।',
    );
  });

  testWidgets('নতুন করে শুরু: "না" চাপলে থাকে, "হ্যাঁ" চাপলে মুছে যায়',
      (WidgetTester tester) async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    await store.save(
      const KhatamPlan(startKey: '2026-10-31', days: 30, juzDone: 4),
    );
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('khatam-restart')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('khatam-reset-no')));
    await settle(tester);
    expect(await store.load(), isNotNull);
    expect(find.byKey(const Key('khatam-done')), findsOneWidget);

    await tester.tap(find.byKey(const Key('khatam-restart')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('khatam-reset-yes')));
    await settle(tester);
    expect(await store.load(), isNull);
    expect(find.byKey(const Key('khatam-days-30')), findsOneWidget);
  });
}