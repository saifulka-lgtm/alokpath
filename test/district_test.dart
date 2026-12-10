import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/area_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('৬৪ জেলার তালিকা', () {
    test('ঠিক ৬৪টি; আইডি ও নাম অনন্য', () {
      expect(kDistricts.length, 64);
      expect(kDistricts.map((District d) => d.id).toSet().length, 64);
      expect(kDistricts.map((District d) => d.nameBn).toSet().length, 64);
    });

    test('প্রথম ৮টি বিভাগীয় শহর, ঢাকা সবার আগে (ডিফল্ট)', () {
      expect(kMainDistrictCount, 8);
      expect(
        kDistricts.take(8).map((District d) => d.id).toList(),
        <String>[
          'dhaka',
          'chattogram',
          'rajshahi',
          'khulna',
          'barishal',
          'sylhet',
          'rangpur',
          'mymensingh',
        ],
      );
    });

    test('সব স্থানাঙ্ক বাংলাদেশের সীমার ভেতরে', () {
      for (final District d in kDistricts) {
        expect(d.latitude, inInclusiveRange(20.5, 26.7), reason: d.id);
        expect(d.longitude, inInclusiveRange(88.0, 92.8), reason: d.id);
      }
    });

    test('সব জেলায় নামাজের হিসাব চলে; ক্রম ঠিক, জোহর ১১টায়, মাগরিব ১৭টায়', () {
      const PrayerCalculator calculator = PrayerCalculator();
      for (final District d in kDistricts) {
        final DayPrayerTimes t = calculator.timesFor(d, DateTime.utc(2026, 10, 25));
        final List<DateTime> times = t.entries.map((PrayerEntry e) => e.time).toList();
        for (int i = 1; i < times.length; i++) {
          expect(times[i].isAfter(times[i - 1]), isTrue, reason: '${d.id} ক্রম $i');
        }
        expect(t.timeOf(PrayerKind.dhuhr).hour, 11, reason: d.id);
        expect(t.timeOf(PrayerKind.maghrib).hour, 17, reason: d.id);
      }
    });
  });

  group('জেলা বাছাই-পাতা', () {
    Future<AppServices> openPicker(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final AppServices services = makeServices();
      await tester.pumpWidget(AlokpathApp(services: services));
      await settle(tester);
      await tester.tap(navLabel(AppStrings.tabMore).first);
      await settle(tester);
      await tester.tap(find.text(AppStrings.settings));
      await settle(tester);
      await tester.tap(find.text(AppStrings.areaSetting));
      await settle(tester);
      return services;
    }

    /// তালিকার সারির ভেতরের নাম (খোঁজার ঘরের লেখা বাদ)।
    Finder rowNamed(String name) {
      return find.descendant(of: find.byType(ListTile), matching: find.text(name));
    }

    testWidgets('খুঁজে সিলেট বাছলে এলাকা বদলায়', (WidgetTester tester) async {
      final AppServices services = await openPicker(tester);

      await tester.enterText(find.byType(TextField), 'সিলেট');
      await settle(tester);
      expect(rowNamed('সিলেট'), findsOneWidget);
      await tester.tap(rowNamed('সিলেট'));
      await settle(tester);

      expect(services.settings.district.id, 'sylhet');
    });

    testWidgets('বিভাগীয় শহরের বাইরের জেলাও খুঁজে বাছা যায়', (WidgetTester tester) async {
      final AppServices services = await openPicker(tester);

      await tester.enterText(find.byType(TextField), 'কক্সবাজার');
      await settle(tester);
      expect(rowNamed('কক্সবাজার'), findsOneWidget);
      await tester.tap(rowNamed('কক্সবাজার'));
      await settle(tester);

      expect(services.settings.district.id, 'coxsbazar');
    });

    testWidgets('না মিললে "পাওয়া যায়নি" দেখায়', (WidgetTester tester) async {
      await openPicker(tester);

      await tester.enterText(find.byType(TextField), 'zzz');
      await settle(tester);

      expect(find.text(AreaStrings.noResult), findsOneWidget);
    });
  });
}