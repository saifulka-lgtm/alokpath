import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/tasbih/data/shared_prefs_tasbih_store.dart';
import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';
import 'package:alokpath/features/tasbih/presentation/tasbih_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices servicesWith(TasbihStore store) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      tasbih: store,
    );
  }

  Future<void> pumpScreen(WidgetTester tester, AppServices s) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: AppScope(services: s, child: const TasbihScreen())),
    );
    await settle(tester);
  }

  test('অবস্থা: গোনা, রিসেট ও লক্ষ্য বদল', () {
    TasbihState s = const TasbihState();
    expect(s.count, 0);
    expect(s.target, 33);
    s = s.tapped().tapped();
    expect(s.count, 2);
    s = s.withTarget(99);
    expect(s.count, 2);
    expect(s.target, 99);
    s = s.reset();
    expect(s.count, 0);
    expect(s.target, 99);
  });

  test('লক্ষ্য পূর্ণ হওয়া ও অগ্রগতি', () {
    const TasbihState almost = TasbihState(count: 32, target: 33);
    expect(almost.completed, isFalse);
    expect(almost.tapped().completed, isTrue);
    expect(almost.tapped().progress, 1.0);
    const TasbihState free = TasbihState(count: 500, target: 0);
    expect(free.hasTarget, isFalse);
    expect(free.completed, isFalse);
    expect(free.progress, 0);
  });

  test('ভুল মান নিরাপদ মানে ফেরে; সর্বোচ্চ সীমা পার হয় না', () {
    final TasbihState bad = TasbihState.safe(count: -5, target: 7);
    expect(bad.count, 0);
    expect(bad.target, 33);
    final TasbihState max = TasbihState.safe(count: 5000000, target: 99);
    expect(max.count, TasbihState.maxCount);
    expect(max.tapped().count, TasbihState.maxCount);
  });

  test('SharedPrefs: সংরক্ষণ ও পড়া; ভুল মান বাদ', () async {
    final SharedPrefsTasbihStore store = SharedPrefsTasbihStore();
    await store.save(const TasbihState(count: 5, target: 99));
    final TasbihState loaded = await store.load();
    expect(loaded.count, 5);
    expect(loaded.target, 99);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'tasbih_count': -9,
      'tasbih_target': 7,
    });
    final TasbihState fixed = await SharedPrefsTasbihStore().load();
    expect(fixed.count, 0);
    expect(fixed.target, 33);
  });

  testWidgets('তিনবার ট্যাপে সংখ্যা ৩ ও সংরক্ষিত; রিসেটে ০', (WidgetTester tester) async {
    final MemoryTasbihStore store = MemoryTasbihStore();
    await pumpScreen(tester, servicesWith(store));

    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('tasbih-tap')));
      await tester.pump();
    }
    await settle(tester);
    expect(find.text('৩'), findsOneWidget);
    expect((await store.load()).count, 3);

    await tester.tap(find.byKey(const Key('tasbih-reset')));
    await settle(tester);
    expect(find.text('০'), findsOneWidget);
    expect((await store.load()).count, 0);
  });

  testWidgets('লক্ষ্য পূর্ণ হলে বার্তা দেখায়', (WidgetTester tester) async {
    final MemoryTasbihStore store =
        MemoryTasbihStore(const TasbihState(count: 32, target: 33));
    await pumpScreen(tester, servicesWith(store));

    expect(find.byKey(const Key('tasbih-done')), findsNothing);
    await tester.tap(find.byKey(const Key('tasbih-tap')));
    await settle(tester);
    expect(find.byKey(const Key('tasbih-done')), findsOneWidget);
  });

  testWidgets('লক্ষ্য বদলালে সংরক্ষিত হয়', (WidgetTester tester) async {
    final MemoryTasbihStore store = MemoryTasbihStore();
    await pumpScreen(tester, servicesWith(store));

    await tester.tap(find.byKey(const Key('tasbih-target-99')));
    await settle(tester);
    expect((await store.load()).target, 99);
  });
}