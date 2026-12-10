import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/app/home_shell.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  /// ফোনের মতো চওড়া (প্রায় ৩৯২ পিক্সেল), লম্বায় বড়, যাতে তালিকা পুরো দেখা যায়।
  Future<void> openApp(
    WidgetTester tester, {
    required Brightness brightness,
    required double appScale,
    required double systemScale,
  }) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.75;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    tester.platformDispatcher.textScaleFactorTestValue = systemScale;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    final AppServices services = makeServices();
    await services.settings.setTextScale(appScale);
    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);
  }

  /// ত্রুটি থাকলে তালিকায় জমা রাখে (থামে না), যাতে সব সমস্যা একবারে জানা যায়।
  void collect(WidgetTester tester, List<String> failures, String where) {
    final Object? ex = tester.takeException();
    if (ex != null) {
      final String first = ex.toString().split('\n').first;
      failures.add('$where: $first');
    }
  }

  /// পাঁচটি ট্যাব ঘুরে, "আরও"-র প্রতিটি পাতা খুলে দেখে কোথাও উপচে পড়া বা ত্রুটি আছে কি না।
  Future<void> walkEverything(WidgetTester tester, String label) async {
    final List<String> failures = <String>[];
    collect(tester, failures, 'শুরুতেই');

    final List<String> tabs = <String>[
      AppStrings.tabPrayer,
      AppStrings.tabQuran,
      AppStrings.tabDua,
      AppStrings.tabQibla,
      AppStrings.tabMore,
    ];
    for (final String t in tabs) {
      await tester.tap(navLabel(t).first);
      await settle(tester);
      collect(tester, failures, 'ট্যাব "$t"');
    }

    // এখন "আরও" ট্যাবে আছি।
    final int count = find.byType(ListTile).evaluate().length;
    expect(count, greaterThan(5));
    for (int i = 0; i < count; i++) {
      final Finder tile = find.byType(ListTile).at(i);
      final Widget? titleWidget = tester.widget<ListTile>(tile).title;
      final String title = titleWidget is Text ? (titleWidget.data ?? '$i') : '$i';

      await tester.tap(tile);
      await settle(tester);
      collect(tester, failures, 'পাতা "$title"');

      await tester.pageBack();
      await settle(tester);
    }

    expect(failures, isEmpty, reason: '($label) সমস্যা: ${failures.join(' | ')}');
  }

  testWidgets('ফোন ডার্ক মোডে থাকলে অ্যাপ ডার্ক থিম নেয়', (WidgetTester tester) async {
    await openApp(
      tester,
      brightness: Brightness.dark,
      appScale: 1.0,
      systemScale: 1.0,
    );
    final BuildContext ctx = tester.element(find.byType(HomeShell));
    expect(Theme.of(ctx).brightness, Brightness.dark);
  });

  testWidgets('ফোন হালকা মোডে থাকলে অ্যাপ হালকা থিম নেয়', (WidgetTester tester) async {
    await openApp(
      tester,
      brightness: Brightness.light,
      appScale: 1.0,
      systemScale: 1.0,
    );
    final BuildContext ctx = tester.element(find.byType(HomeShell));
    expect(Theme.of(ctx).brightness, Brightness.light);
  });

  testWidgets(
    'হালকা থিম, স্বাভাবিক লেখা: সব পাতা ঠিক',
    (WidgetTester tester) async {
      await openApp(
        tester,
        brightness: Brightness.light,
        appScale: 1.0,
        systemScale: 1.0,
      );
      await walkEverything(tester, 'হালকা, ১.০');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets(
    'ডার্ক থিম, স্বাভাবিক লেখা: সব পাতা ঠিক',
    (WidgetTester tester) async {
      await openApp(
        tester,
        brightness: Brightness.dark,
        appScale: 1.0,
        systemScale: 1.0,
      );
      await walkEverything(tester, 'ডার্ক, ১.০');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets(
    'হালকা থিম, বড় লেখা (অ্যাপ ১.৩ × ফোন ১.৩): সব পাতা ঠিক',
    (WidgetTester tester) async {
      await openApp(
        tester,
        brightness: Brightness.light,
        appScale: 1.3,
        systemScale: 1.3,
      );
      await walkEverything(tester, 'হালকা, বড় লেখা');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets(
    'ডার্ক থিম, বড় লেখা (অ্যাপ ১.৩ × ফোন ১.৩): সব পাতা ঠিক',
    (WidgetTester tester) async {
      await openApp(
        tester,
        brightness: Brightness.dark,
        appScale: 1.3,
        systemScale: 1.3,
      );
      await walkEverything(tester, 'ডার্ক, বড় লেখা');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}