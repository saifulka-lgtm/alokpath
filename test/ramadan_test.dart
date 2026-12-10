import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/ramadan/domain/ramadan_plan.dart';
import 'package:alokpath/features/reminders/domain/reminder_coordinator.dart';
import 'package:alokpath/features/reminders/domain/reminder_scheduler.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/settings_store.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/ramadan_strings.dart';
import 'package:alokpath/l10n/reminder_strings.dart';

import 'test_helpers.dart';

class _RecordingScheduler implements ReminderScheduler {
  List<ReminderMessage> last = <ReminderMessage>[];
  int cancels = 0;

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> replaceAll(List<ReminderMessage> messages) async => last = messages;

  @override
  Future<void> cancelAll() async => cancels++;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  final District dhaka = districtById('dhaka');
  const PrayerCalculator calculator = PrayerCalculator();

  group('সূর্যাস্ত', () {
    test('ঢাকা, ২৫ অক্টোবর: সূর্যাস্ত আসর ও ইশার মাঝে', () {
      final DayPrayerTimes t = calculator.timesFor(dhaka, DateTime.utc(2026, 10, 25));

      expect(t.sunset.hour, 17);
      expect(t.sunset.isAfter(t.timeOf(PrayerKind.asr)), isTrue);
      expect(t.sunset.isBefore(t.timeOf(PrayerKind.isha)), isTrue);
    });
  });

  group('প্রথম রোজার তারিখ', () {
    test('হিজরি হিসাব: ১৪৪৮ রমজানের শুরু (সমন্বয় -১ ও ০)', () {
      final DateTime today = DateTime.utc(2026, 10, 27);

      expect(
        ramadanStartAuto(bdToday: today, hijriAdjust: -1),
        DateTime.utc(2027, 2, 9),
      );
      expect(
        ramadanStartAuto(bdToday: today, hijriAdjust: 0),
        DateTime.utc(2027, 2, 8),
      );
    });

    test('রমজান চলাকালে একই বছরের শুরু; রমজান পার হলে পরের বছরের', () {
      expect(
        ramadanStartAuto(bdToday: DateTime.utc(2027, 2, 20), hijriAdjust: -1),
        DateTime.utc(2027, 2, 9),
      );
      expect(
        ramadanStartAuto(bdToday: DateTime.utc(2027, 3, 25), hijriAdjust: -1).year,
        2028,
      );
    });

    test('হাতে বেছে নেওয়া তারিখ কাছাকাছি হলে গ্রহণ, দূরের হলে উপেক্ষা', () {
      final DateTime today = DateTime.utc(2026, 10, 27);

      expect(
        ramadanStart(
          bdToday: today,
          hijriAdjust: -1,
          manual: DateTime.utc(2027, 2, 10),
        ),
        DateTime.utc(2027, 2, 10),
      );
      expect(
        ramadanStart(
          bdToday: today,
          hijriAdjust: -1,
          manual: DateTime.utc(2026, 2, 19),
        ),
        DateTime.utc(2027, 2, 9),
      );
    });
  });

  group('রোজার তালিকা', () {
    test('৩০ দিন, ধারাবাহিক তারিখ, সেহরি ইফতারের আগে', () {
      final List<RamadanDay> days = buildRamadanDays(
        district: dhaka,
        start: DateTime.utc(2027, 2, 9),
        sehriMarginMinutes: 0,
      );

      expect(days.length, 30);
      expect(days.first.number, 1);
      expect(days.last.number, 30);
      for (int i = 0; i < days.length; i++) {
        expect(days[i].date, DateTime.utc(2027, 2, 9).add(Duration(days: i)));
        expect(days[i].sehriEnd.isBefore(days[i].iftar), isTrue);
        expect(days[i].sehriEnd.hour, inInclusiveRange(4, 5));
        expect(days[i].iftar.hour, inInclusiveRange(17, 18));
      }
    });

    test('সেহরির সমন্বয় ৫ মিনিট দিলে সেহরির শেষ ঠিক ৫ মিনিট আগে হয়', () {
      final DateTime start = DateTime.utc(2027, 2, 9);
      final List<RamadanDay> zero =
          buildRamadanDays(district: dhaka, start: start, sehriMarginMinutes: 0);
      final List<RamadanDay> five =
          buildRamadanDays(district: dhaka, start: start, sehriMarginMinutes: 5);

      expect(
        zero.first.sehriEnd.difference(five.first.sehriEnd),
        const Duration(minutes: 5),
      );
      expect(zero.first.iftar, five.first.iftar);
    });
  });

  group('রমজানের রিমাইন্ডার পরিকল্পনা', () {
    final List<RamadanDay> days = buildRamadanDays(
      district: dhaka,
      start: DateTime.utc(2027, 2, 9),
      sehriMarginMinutes: 0,
    );

    test('রমজানের মাঝে সেহরি ও ইফতার দুটো চালু: ৭ দিন × ২ = ১৪টি, আইডি আলাদা, ক্রমে সাজানো',
        () {
      final DateTime now = DateTime.utc(2027, 2, 12);
      final List<RamadanReminderItem> items =
          buildRamadanReminders(days: days, bdNow: now, sehri: true, iftar: true);

      expect(items.length, 14);
      expect(items.map((RamadanReminderItem i) => i.id).toSet().length, 14);
      for (int i = 1; i < items.length; i++) {
        expect(items[i].time.isAfter(items[i - 1].time), isTrue);
      }
    });

    test('সেহরির রিমাইন্ডার সেহরির শেষের ১৫ মিনিট আগে; ইফতারেরটা ইফতারের সময়ে', () {
      final List<RamadanReminderItem> items = buildRamadanReminders(
        days: days,
        bdNow: DateTime.utc(2027, 2, 12),
        sehri: true,
        iftar: true,
      );

      final RamadanReminderItem sehri =
          items.firstWhere((RamadanReminderItem i) => i.event == RamadanEvent.sehri);
      final RamadanReminderItem iftar =
          items.firstWhere((RamadanReminderItem i) => i.event == RamadanEvent.iftar);

      expect(sehri.eventTime.difference(sehri.time), const Duration(minutes: 15));
      expect(iftar.eventTime, iftar.time);
    });

    test('শুধু ইফতার চালু: ৭টি; রমজানের বাইরে: কিছুই নয়', () {
      expect(
        buildRamadanReminders(
          days: days,
          bdNow: DateTime.utc(2027, 2, 12),
          sehri: false,
          iftar: true,
        ).length,
        7,
      );
      expect(
        buildRamadanReminders(
          days: days,
          bdNow: DateTime.utc(2026, 10, 27),
          sehri: true,
          iftar: true,
        ),
        isEmpty,
      );
    });
  });

  group('SettingsController রমজানের সেটিং', () {
    test('সংরক্ষণ হয় এবং নতুন কন্ট্রোলার তা পড়ে; মুছলে আবার স্বয়ংক্রিয়', () async {
      final MemorySettingsStore store = MemorySettingsStore();
      final SettingsController c = SettingsController(store);

      await c.setRamadanStart(DateTime.utc(2027, 2, 10));
      await c.setSehriMargin(5);
      await c.setSehriReminder(true);
      await c.setIftarReminder(true);

      expect(store.ramadanStart, '2027-02-10');
      expect(store.sehriMargin, 5);

      final SettingsController again = SettingsController(store);
      await again.load();
      expect(again.ramadanStart, DateTime.utc(2027, 2, 10));
      expect(again.sehriMargin, 5);
      expect(again.sehriReminder, isTrue);
      expect(again.iftarReminder, isTrue);
      expect(again.anyReminderOn, isTrue);

      await again.setRamadanStart(null);
      expect(store.ramadanStart, isNull);
      expect(again.ramadanStart, isNull);
    });

    test('ডিফল্ট ও ভুল মান', () async {
      final SettingsController c = SettingsController(
        MemorySettingsStore(sehriMargin: 99, ramadanStart: 'ভুল'),
      );
      await c.load();

      expect(c.sehriMargin, 0);
      expect(c.ramadanStart, isNull);
      expect(c.sehriReminder, isFalse);
      expect(c.anyReminderOn, isFalse);
      expect(() => c.setSehriMargin(7), throwsArgumentError);
    });
  });

  group('ReminderCoordinator: রমজানের রিমাইন্ডার', () {
    test('সেহরি ও ইফতার চালু হলে ১৪টি বার্তা সাজে; বন্ধ করলে সব মুছে যায়', () async {
      final SettingsController settings = SettingsController(MemorySettingsStore());
      final _RecordingScheduler fake = _RecordingScheduler();
      final ReminderCoordinator coordinator = ReminderCoordinator(
        settings: settings,
        scheduler: fake,
        nameOf: (PrayerKind k) => k.name,
        now: () => DateTime.utc(2027, 2, 12),
      );

      coordinator.start();
      await coordinator.whenIdle();
      expect(fake.cancels, 1);

      await settings.setSehriReminder(true);
      await settings.setIftarReminder(true);
      await coordinator.whenIdle();

      expect(fake.last.length, 14);
      expect(fake.last.first.title, RamadanStrings.sehriNotifTitle);
      expect(
        fake.last.any((ReminderMessage m) => m.title == RamadanStrings.iftarNotifTitle),
        isTrue,
      );

      await settings.setSehriReminder(false);
      await settings.setIftarReminder(false);
      await coordinator.whenIdle();
      expect(fake.cancels, greaterThanOrEqualTo(2));

      coordinator.dispose();
    });
  });

  group('স্ক্রিন', () {
    Future<AppServices> openRamadan(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final AppServices services = makeServices();
      await tester.pumpWidget(AlokpathApp(services: services));
      await settle(tester);
      await tester.tap(navLabel(AppStrings.tabMore).first);
      await settle(tester);
      await tester.tap(find.text(AppStrings.ramadan));
      await settle(tester);
      return services;
    }

    testWidgets('"আরও" থেকে রমজান স্ক্রিন খোলে', (WidgetTester tester) async {
      await openRamadan(tester);

      expect(find.text(RamadanStrings.startTitle), findsOneWidget);
      expect(find.text(RamadanStrings.approxNote), findsOneWidget);
      expect(find.text(RamadanStrings.marginTitle), findsOneWidget);
    });

    testWidgets('সেহরির রিমাইন্ডার চালু করলে অনুমতির বার্তা আসে, মানলে চালু হয়',
        (WidgetTester tester) async {
      final AppServices services = await openRamadan(tester);

      await tester.tap(find.widgetWithText(SwitchListTile, RamadanStrings.sehriReminder));
      await settle(tester);
      expect(find.text(ReminderStrings.permissionTitle), findsOneWidget);

      await tester.tap(find.text(ReminderStrings.allow));
      await settle(tester);

      expect(services.settings.sehriReminder, isTrue);
    });

    testWidgets('সেহরির সমন্বয় বদলানো যায়', (WidgetTester tester) async {
      final AppServices services = await openRamadan(tester);

      await tester.tap(find.text(RamadanStrings.marginMinutes('৫')));
      await settle(tester);

      expect(services.settings.sehriMargin, 5);
    });
  });
}