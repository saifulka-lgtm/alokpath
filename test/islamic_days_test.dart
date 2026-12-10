import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/hijri/domain/hijri_calendar.dart';
import 'package:alokpath/features/islamic_days/domain/islamic_days.dart';
import 'package:alokpath/features/islamic_days/presentation/islamic_days_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices services() {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    AppServices s,
    DateTime now,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          services: s,
          child: IslamicDaysScreen(now: () => now),
        ),
      ),
    );
    await settle(tester);
  }

  String textOf(WidgetTester tester, String key) {
    return tester.widget<Text>(find.byKey(Key(key))).data!;
  }

  test('প্রতিটি দিবসের আগামী তারিখের হিজরি মাস-দিন মেলে', () {
    final DateTime today = DateTime(2026, 11, 1);
    final DateTime start = DateTime.utc(2026, 11, 1);
    for (final IslamicDay d in islamicDays) {
      final DateTime? n = nextOccurrence(d, today);
      expect(n, isNotNull, reason: d.id);
      expect(n!.isBefore(start), isFalse, reason: d.id);
      expect(n.difference(start).inDays, lessThan(357), reason: d.id);
      final HijriDate h = hijriFromGregorian(n);
      expect(h.month, d.month, reason: d.id);
      expect(h.day, d.day, reason: d.id);
    }
  });

  test('হিজরি সমন্বয় দিলেও তারিখ মেলে', () {
    final DateTime today = DateTime(2026, 11, 1);
    for (final IslamicDay d in islamicDays) {
      final DateTime? n = nextOccurrence(d, today, adjustDays: 1);
      expect(n, isNotNull, reason: d.id);
      final HijriDate h = hijriFromGregorian(n!, adjustDays: 1);
      expect(h.month, d.month, reason: d.id);
      expect(h.day, d.day, reason: d.id);
    }
  });

  test('upcomingDays: ছয়টি, আগে-আসাটা আগে সাজানো', () {
    final List<UpcomingDay> list = upcomingDays(DateTime(2026, 11, 1));
    expect(list.length, islamicDays.length);
    for (int i = 1; i < list.length; i++) {
      expect(list[i].date.isBefore(list[i - 1].date), isFalse);
    }
    for (final UpcomingDay u in list) {
      expect(u.daysLeft, greaterThanOrEqualTo(0));
    }
  });

  testWidgets('ছয়টি দিবসই কার্ড হিসেবে দেখায়', (WidgetTester tester) async {
    await pumpScreen(tester, services(), DateTime(2026, 11, 1));

    for (final IslamicDay d in islamicDays) {
      expect(find.byKey(Key('islamic-day-${d.id}')), findsOneWidget);
    }
  });

  testWidgets('দিবসের দিনে "আজ" ও অন্যগুলোতে "আর … দিন" দেখায়',
      (WidgetTester tester) async {
    final AppServices s = services();
    final IslamicDay ramadan =
        islamicDays.firstWhere((IslamicDay d) => d.id == 'ramadan-start');
    final DateTime day = nextOccurrence(
      ramadan,
      DateTime(2026, 11, 1),
      adjustDays: s.settings.hijriAdjust,
    )!;
    await pumpScreen(tester, s, day);

    expect(textOf(tester, 'islamic-left-ramadan-start'), 'আজ');
    expect(textOf(tester, 'islamic-left-eid-fitr').startsWith('আর '), isTrue);
  });
}