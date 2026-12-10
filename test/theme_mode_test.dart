import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/app/home_shell.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/settings/data/shared_prefs_theme_mode_store.dart';
import 'package:alokpath/features/settings/domain/theme_mode_controller.dart';
import 'package:alokpath/features/settings/presentation/settings_screen.dart';
import 'package:alokpath/l10n/theme_strings.dart';

import 'test_helpers.dart';

class _BrokenStore implements ThemeModeStore {
  @override
  Future<String?> read() async => throw Exception('পড়া যায়নি');

  @override
  Future<void> write(String value) async => throw Exception('লেখা যায়নি');
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('parse: অচেনা বা ফাঁকা মানে "ফোনের মতো"', () {
    expect(ThemeModeController.parse(null), ThemeMode.system);
    expect(ThemeModeController.parse('xyz'), ThemeMode.system);
    expect(ThemeModeController.parse('light'), ThemeMode.light);
    expect(ThemeModeController.parse('dark'), ThemeMode.dark);
  });

  test('শুরুতে "ফোনের মতো"; বদলালে সংরক্ষিত হয়; নতুন কন্ট্রোলার সেটা ফিরে পায়', () async {
    final MemoryThemeModeStore store = MemoryThemeModeStore();
    final ThemeModeController a = ThemeModeController(store);
    expect(a.mode, ThemeMode.system);
    await a.setMode(ThemeMode.dark);
    expect(a.mode, ThemeMode.dark);

    final ThemeModeController b = ThemeModeController(store);
    await b.load();
    expect(b.mode, ThemeMode.dark);
  });

  test('SharedPrefs স্টোর: সংরক্ষণ করলে নতুন স্টোরেও থাকে', () async {
    final ThemeModeController a = ThemeModeController(SharedPrefsThemeModeStore());
    await a.setMode(ThemeMode.light);
    final ThemeModeController b = ThemeModeController(SharedPrefsThemeModeStore());
    await b.load();
    expect(b.mode, ThemeMode.light);
  });

  test('স্টোর ভেঙে গেলেও অ্যাপ চলে: load-এ "ফোনের মতো", setMode-এ ত্রুটি আসে না', () async {
    final ThemeModeController c = ThemeModeController(_BrokenStore());
    await c.load();
    expect(c.mode, ThemeMode.system);
    await c.setMode(ThemeMode.dark);
    expect(c.mode, ThemeMode.dark);
  });

  testWidgets('পছন্দ ফোনের মোডের চেয়ে প্রাধান্য পায়', (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final AppServices services = makeServices();
    await services.themeMode.setMode(ThemeMode.dark);
    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);

    BuildContext ctx = tester.element(find.byType(HomeShell));
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await services.themeMode.setMode(ThemeMode.light);
    await settle(tester);
    ctx = tester.element(find.byType(HomeShell));
    expect(Theme.of(ctx).brightness, Brightness.light);
  });

  testWidgets('সেটিংসের "থিম" কার্ড থেকে বেছে নিলে পছন্দ বদলায়', (WidgetTester tester) async {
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
        home: const SettingsScreen(),
      ),
    );
    await settle(tester);

    expect(services.themeMode.mode, ThemeMode.system);
    await tester.tap(find.text(ThemeStrings.dark));
    await settle(tester);
    expect(services.themeMode.mode, ThemeMode.dark);

    await tester.tap(find.text(ThemeStrings.light));
    await settle(tester);
    expect(services.themeMode.mode, ThemeMode.light);
  });
}