import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/reminders/domain/reminder_coordinator.dart';
import 'package:alokpath/features/reminders/domain/reminder_plan.dart';
import 'package:alokpath/features/reminders/domain/reminder_scheduler.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/settings_store.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/reminder_strings.dart';

import 'test_helpers.dart';

/// নকল সময়সূচিকারক: কী করতে বলা হলো তা মনে রাখে।
class FakeScheduler implements ReminderScheduler {
  bool allow = true;
  int inits = 0;
  int cancels = 0;
  int replaces = 0;
  int permissionRequests = 0;
  List<ReminderMessage> last = <ReminderMessage>[];

  @override
  Future<void> init() async => inits++;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allow;
  }

  @override
  Future<void> replaceAll(List<ReminderMessage> messages) async {
    replaces++;
    last = messages;
  }

  @override
  Future<void> cancelAll() async {
    cancels++;
    last = <ReminderMessage>[];
  }
}

void main() {
  final District dhaka = districtById('dhaka');

  group('buildReminderPlan', () {
    test('সব ওয়াক্ত চালু: ৭ দিন × ৫ = ৩৫টি, আইডি আলাদা, সময়ের ক্রমে', () {
      final DateTime now = DateTime.utc(2026, 1, 10);
      final List<ReminderItem> plan = buildReminderPlan(
        district: dhaka,
        enabled: kReminderKinds.toSet(),
        bdNow: now,
      );

      expect(plan.length, 35);
      expect(plan.map((ReminderItem i) => i.id).toSet().length, 35);
      expect(plan.every((ReminderItem i) => i.time.isAfter(now)), isTrue);
      for (int i = 1; i < plan.length; i++) {
        expect(plan[i].time.isAfter(plan[i - 1].time), isTrue);
      }
    });

    test('আজকের সব ওয়াক্ত পার হলে আগামীকাল থেকে শুরু', () {
      final List<ReminderItem> plan = buildReminderPlan(
        district: dhaka,
        enabled: kReminderKinds.toSet(),
        bdNow: DateTime.utc(2026, 1, 10, 23, 59),
      );

      expect(plan.length, 30);
      expect(plan.first.id, 1010);
      expect(plan.first.kind, PrayerKind.fajr);
    });

    test('শুধু ফজর চালু: ৭টি', () {
      final List<ReminderItem> plan = buildReminderPlan(
        district: dhaka,
        enabled: <PrayerKind>{PrayerKind.fajr},
        bdNow: DateTime.utc(2026, 1, 10),
      );

      expect(plan.length, 7);
      expect(plan.every((ReminderItem i) => i.kind == PrayerKind.fajr), isTrue);
    });

    test('কিছু চালু না থাকলে খালি', () {
      final List<ReminderItem> plan = buildReminderPlan(
        district: dhaka,
        enabled: <PrayerKind>{},
        bdNow: DateTime.utc(2026, 1, 10),
      );

      expect(plan, isEmpty);
    });
  });

  group('SettingsController রিমাইন্ডার', () {
    test('চালু করলে সংরক্ষণ হয় এবং নতুন কন্ট্রোলার তা পড়ে', () async {
      final MemorySettingsStore store = MemorySettingsStore();
      final SettingsController c = SettingsController(store);

      await c.setReminder(PrayerKind.fajr, true);
      await c.setReminder(PrayerKind.isha, true);
      await c.setReminder(PrayerKind.fajr, false);

      expect(store.reminders, <String>{'isha'});

      final SettingsController again = SettingsController(store);
      await again.load();
      expect(again.reminders, <PrayerKind>{PrayerKind.isha});
    });

    test('সূর্যোদয়ে রিমাইন্ডার দিলে ArgumentError; অজানা সংরক্ষিত নাম বাদ যায়', () async {
      final SettingsController c = SettingsController(
        MemorySettingsStore(reminders: <String>{'fajr', 'অজানা', 'sunrise'}),
      );
      await c.load();

      expect(c.reminders, <PrayerKind>{PrayerKind.fajr});
      expect(() => c.setReminder(PrayerKind.sunrise, true), throwsArgumentError);
    });
  });

  group('ReminderCoordinator', () {
    test('চালু রিমাইন্ডার অনুযায়ী সাজায়, এলাকা/ওয়াক্ত বদলালে আবার, আকার বদলালে নয়',
        () async {
      final SettingsController settings = SettingsController(MemorySettingsStore());
      final FakeScheduler fake = FakeScheduler();
      final ReminderCoordinator coordinator = ReminderCoordinator(
        settings: settings,
        scheduler: fake,
        nameOf: (PrayerKind k) => 'N-${k.name}',
        now: () => DateTime.utc(2026, 1, 10),
      );

      // কিছু চালু না থাকলে শুধু মুছে ফেলে।
      coordinator.start();
      await coordinator.whenIdle();
      expect(fake.cancels, 1);
      expect(fake.replaces, 0);

      await settings.setReminder(PrayerKind.fajr, true);
      await coordinator.whenIdle();
      expect(fake.last.length, 7);
      expect(fake.last.first.title, 'N-fajr');
      expect(fake.last.first.body.contains(dhaka.nameBn), isTrue);

      await settings.setReminder(PrayerKind.isha, true);
      await coordinator.whenIdle();
      expect(fake.last.length, 14);

      final int before = fake.replaces;
      await settings.setTextScale(1.15);
      await coordinator.whenIdle();
      expect(fake.replaces, before);

      await settings.setDistrict(districtById('chattogram'));
      await coordinator.whenIdle();
      expect(fake.replaces, before + 1);
      expect(fake.last.first.body.contains('চট্টগ্রাম'), isTrue);

      coordinator.dispose();
    });
  });

  group('সেটিংস স্ক্রিনে রিমাইন্ডার সুইচ', () {
    Future<AppServices> openSettings(WidgetTester tester, FakeScheduler fake) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final AppServices services = AppServices(
        quranSource: const SampleQuranSource(),
        bookmarks: InMemoryBookmarks(),
        progress: InMemoryProgress(),
        reminderScheduler: fake,
      );
      await tester.pumpWidget(AlokpathApp(services: services));
      await settle(tester);

      await tester.tap(navLabel(AppStrings.tabMore).first);
      await settle(tester);
      await tester.tap(find.text(AppStrings.settings));
      await settle(tester);
      return services;
    }

    testWidgets('অনুমতি দিলে রিমাইন্ডার চালু হয়', (WidgetTester tester) async {
      final FakeScheduler fake = FakeScheduler();
      final AppServices services = await openSettings(tester, fake);

      await tester.tap(find.widgetWithText(SwitchListTile, AppStrings.fajr));
      await settle(tester);
      expect(find.text(ReminderStrings.permissionTitle), findsOneWidget);

      await tester.tap(find.text(ReminderStrings.allow));
      await settle(tester);

      expect(fake.permissionRequests, 1);
      expect(services.settings.isReminderOn(PrayerKind.fajr), isTrue);
    });

    testWidgets('"এখন না" চাপলে চালু হয় না, অনুমতিও চাওয়া হয় না', (WidgetTester tester) async {
      final FakeScheduler fake = FakeScheduler();
      final AppServices services = await openSettings(tester, fake);

      await tester.tap(find.widgetWithText(SwitchListTile, AppStrings.fajr));
      await settle(tester);
      await tester.tap(find.text(ReminderStrings.notNow));
      await settle(tester);

      expect(fake.permissionRequests, 0);
      expect(services.settings.reminders, isEmpty);
    });

    testWidgets('ফোন অনুমতি না দিলে চালু হয় না, বার্তা দেখায়', (WidgetTester tester) async {
      final FakeScheduler fake = FakeScheduler()..allow = false;
      final AppServices services = await openSettings(tester, fake);

      await tester.tap(find.widgetWithText(SwitchListTile, AppStrings.fajr));
      await settle(tester);
      await tester.tap(find.text(ReminderStrings.allow));
      await settle(tester);

      expect(services.settings.reminders, isEmpty);
      expect(find.text(ReminderStrings.permissionDenied), findsOneWidget);
    });
  });
}