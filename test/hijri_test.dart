import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/hijri/domain/hijri_calendar.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/settings_store.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/hijri_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('hijriFromGregorian', () {
    test('গাণিতিক হিসাবের পরিচিত তারিখ', () {
      expect(hijriFromGregorian(DateTime.utc(2026, 2, 18)), const HijriDate(1447, 9, 1));
      expect(hijriFromGregorian(DateTime.utc(2026, 3, 20)), const HijriDate(1447, 10, 1));
      expect(hijriFromGregorian(DateTime.utc(2026, 6, 17)), const HijriDate(1448, 1, 1));
      expect(hijriFromGregorian(DateTime.utc(2026, 6, 16)), const HijriDate(1447, 12, 30));
    });

    test('সমন্বয়: -১ দিলে ১৯ ফেব্রুয়ারি ২০২৬ = ১ রমজান (বাংলাদেশের ঘোষণা অনুযায়ী)', () {
      expect(
        hijriFromGregorian(DateTime.utc(2026, 2, 19), adjustDays: -1),
        const HijriDate(1447, 9, 1),
      );
      expect(
        hijriFromGregorian(DateTime.utc(2026, 2, 19), adjustDays: 1),
        const HijriDate(1447, 9, 3),
      );
      expect(
        hijriFromGregorian(DateTime.utc(2026, 2, 19)),
        const HijriDate(1447, 9, 2),
      );
    });

    test('টানা ৮০০ দিনে তারিখ ধারাবাহিক: মাস ২৯ বা ৩০ দিনের, বছর ঠিকমতো বদলায়', () {
      HijriDate prev = hijriFromGregorian(DateTime.utc(2026, 1, 1));
      for (int i = 1; i < 800; i++) {
        final HijriDate cur =
            hijriFromGregorian(DateTime.utc(2026, 1, 1).add(Duration(days: i)));
        if (cur.day == 1) {
          expect(prev.day == 29 || prev.day == 30, isTrue, reason: '$prev -> $cur');
          expect(cur.month, prev.month == 12 ? 1 : prev.month + 1);
          expect(cur.year, prev.month == 12 ? prev.year + 1 : prev.year);
        } else {
          expect(cur.year, prev.year, reason: '$prev -> $cur');
          expect(cur.month, prev.month, reason: '$prev -> $cur');
          expect(cur.day, prev.day + 1, reason: '$prev -> $cur');
        }
        prev = cur;
      }
    });
  });

  group('SettingsController হিজরি সমন্বয়', () {
    test('ডিফল্ট -১, বদলালে সংরক্ষণ হয় এবং নতুন কন্ট্রোলার তা পড়ে', () async {
      final MemorySettingsStore store = MemorySettingsStore();
      final SettingsController c = SettingsController(store);
      await c.load();
      expect(c.hijriAdjust, -1);

      await c.setHijriAdjust(1);
      expect(store.hijriAdjust, 1);

      final SettingsController again = SettingsController(store);
      await again.load();
      expect(again.hijriAdjust, 1);
    });

    test('ভুল সংরক্ষিত মান পেলে ডিফল্টে ফেরে, গ্রহণযোগ্য নয় এমন মান দিলে ArgumentError',
        () async {
      final SettingsController c =
          SettingsController(MemorySettingsStore(hijriAdjust: 5));
      await c.load();

      expect(c.hijriAdjust, -1);
      expect(() => c.setHijriAdjust(2), throwsArgumentError);
    });
  });

  group('স্ক্রিন', () {
    Future<AppServices> start(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final AppServices services = makeServices();
      await tester.pumpWidget(AlokpathApp(services: services));
      await settle(tester);
      await tester.tap(navLabel(AppStrings.tabMore).first);
      await settle(tester);
      return services;
    }

    testWidgets('"আরও" থেকে হিজরি ক্যালেন্ডার খোলে এবং আনুমানিক নোট দেখায়',
        (WidgetTester tester) async {
      await start(tester);

      await tester.tap(find.text(AppStrings.hijri));
      await settle(tester);

      expect(find.text(HijriStrings.todayTitle), findsOneWidget);
      expect(find.text(HijriStrings.approxNote), findsOneWidget);
    });

    testWidgets('সেটিংসে হিজরি সমন্বয় বদলানো যায়', (WidgetTester tester) async {
      final AppServices services = await start(tester);

      await tester.tap(find.text(AppStrings.settings));
      await settle(tester);
      await tester.tap(find.text(HijriStrings.adjustPlus));
      await settle(tester);

      expect(services.settings.hijriAdjust, 1);
    });
  });
}