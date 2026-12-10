import 'dart:async';

import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/ramadan/domain/ramadan_plan.dart';
import 'package:alokpath/features/reminders/domain/reminder_plan.dart';
import 'package:alokpath/features/reminders/domain/reminder_scheduler.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/l10n/ramadan_strings.dart';
import 'package:alokpath/l10n/reminder_strings.dart';

/// সেটিংস (এলাকা/রিমাইন্ডার) বদলালে বা অ্যাপ খুললে রিমাইন্ডার নতুন করে সাজায়।
/// নামাজ এবং রমজানের (সেহরি/ইফতার) রিমাইন্ডার একসাথে সাজে।
/// কোনো ত্রুটি হলে অ্যাপ চলতে থাকে।
class ReminderCoordinator {
  ReminderCoordinator({
    required this.settings,
    required this.scheduler,
    required this.nameOf,
    DateTime Function()? now,
  }) : _now = now ?? bangladeshNow;

  final SettingsController settings;
  final ReminderScheduler scheduler;

  /// ওয়াক্তের বাংলা নাম।
  final String Function(PrayerKind kind) nameOf;
  final DateTime Function() _now;

  Future<void> _tail = Future<void>.value();
  String? _lastSignature;

  /// অ্যাপ খুললে একবার সাজায়, তারপর এলাকা/রিমাইন্ডার বদলালে আবার।
  void start() {
    settings.addListener(_onSettingsChanged);
    unawaited(sync());
  }

  void dispose() {
    settings.removeListener(_onSettingsChanged);
  }

  /// চলমান কাজ শেষ হলে সম্পূর্ণ হয়।
  Future<void> whenIdle() => _tail;

  /// কাজগুলো একটির পর একটি চলে, যাতে দ্রুত সুইচ টিপলে গোলমাল না হয়।
  Future<void> sync() {
    _tail = _tail.then((_) => _run());
    return _tail;
  }

  String _signature() {
    final List<String> names =
        settings.reminders.map((PrayerKind k) => k.name).toList()..sort();
    return '${settings.district.id}|${names.join(',')}'
        '|${settings.sehriReminder}|${settings.iftarReminder}'
        '|${settings.sehriMargin}|${settings.hijriAdjust}'
        '|${settings.ramadanStart?.toIso8601String()}';
  }

  void _onSettingsChanged() {
    // লেখার আকার ইত্যাদি বদলালে নতুন করে সাজানোর দরকার নেই।
    if (_signature() != _lastSignature) {
      unawaited(sync());
    }
  }

  Future<void> _run() async {
    try {
      _lastSignature = _signature();
      await scheduler.init();

      final Set<PrayerKind> enabled = settings.reminders;
      final bool sehriOn = settings.sehriReminder;
      final bool iftarOn = settings.iftarReminder;

      if (enabled.isEmpty && !sehriOn && !iftarOn) {
        await scheduler.cancelAll();
        return;
      }

      final DateTime now = _now();
      final String area = settings.district.nameBn;
      final List<ReminderMessage> messages = <ReminderMessage>[];

      if (enabled.isNotEmpty) {
        final List<ReminderItem> plan = buildReminderPlan(
          district: settings.district,
          enabled: enabled,
          bdNow: now,
        );
        messages.addAll(
          plan.map(
            (ReminderItem i) => ReminderMessage(
              id: i.id,
              bdTime: i.time,
              title: nameOf(i.kind),
              body: ReminderStrings.body(area, formatClock12(i.time)),
            ),
          ),
        );
      }

      if (sehriOn || iftarOn) {
        final DateTime start = ramadanStart(
          bdToday: now,
          hijriAdjust: settings.hijriAdjust,
          manual: settings.ramadanStart,
        );
        final List<RamadanDay> days = buildRamadanDays(
          district: settings.district,
          start: start,
          sehriMarginMinutes: settings.sehriMargin,
        );
        final List<RamadanReminderItem> items = buildRamadanReminders(
          days: days,
          bdNow: now,
          sehri: sehriOn,
          iftar: iftarOn,
        );
        messages.addAll(
          items.map((RamadanReminderItem i) {
            final bool isSehri = i.event == RamadanEvent.sehri;
            final String clock = formatClock12(i.eventTime);
            return ReminderMessage(
              id: i.id,
              bdTime: i.time,
              title: isSehri
                  ? RamadanStrings.sehriNotifTitle
                  : RamadanStrings.iftarNotifTitle,
              body: isSehri
                  ? RamadanStrings.sehriNotifBody(clock)
                  : RamadanStrings.iftarNotifBody(area, clock),
            );
          }),
        );
      }

      await scheduler.replaceAll(messages);
    } catch (_) {
      // রিমাইন্ডার সাজানো ব্যর্থ হলেও অ্যাপ চলবে; পরের বার খুললে আবার চেষ্টা হবে।
    }
  }
}