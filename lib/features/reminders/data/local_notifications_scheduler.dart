import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/reminders/domain/reminder_scheduler.dart';
import 'package:alokpath/l10n/reminder_strings.dart';
import 'package:alokpath/l10n/reminder_test_strings.dart';

/// ফোনের নোটিফিকেশন-ব্যবস্থায় রিমাইন্ডার সাজায় (flutter_local_notifications)।
class LocalNotificationsScheduler implements ReminderScheduler {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// পরীক্ষামূলক নোটিফিকেশনের আইডি (আসল রিমাইন্ডারের আইডি থেকে আলাদা)।
  static const int _testId = 9000;

  bool _ready = false;
  late tz.Location _dhaka;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'prayer_reminders',
      ReminderStrings.channelName,
      channelDescription: ReminderStrings.channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android {
    return _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  }

  @override
  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    _dhaka = tz.getLocation('Asia/Dhaka');
    tz.setLocalLocation(_dhaka);
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    final AndroidFlutterLocalNotificationsPlugin? android = _android;
    if (android == null) return false;

    final bool granted = (await android.requestNotificationsPermission()) ??
        (await android.areNotificationsEnabled()) ??
        false;
    if (!granted) return false;

    // ঠিক সময়ে বাজানোর অনুমতি: না পেলেও রিমাইন্ডার চলবে, শুধু কিছুটা দেরিতে।
    final bool canExact = (await android.canScheduleExactNotifications()) ?? false;
    if (!canExact) {
      await android.requestExactAlarmsPermission();
    }
    return true;
  }

  @override
  Future<void> replaceAll(List<ReminderMessage> messages) async {
    await init();
    await _plugin.cancelAllPendingNotifications();

    final bool canExact =
        (await _android?.canScheduleExactNotifications()) ?? false;
    final AndroidScheduleMode mode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final tz.TZDateTime now = tz.TZDateTime.now(_dhaka);

    for (final ReminderMessage m in messages) {
      // bdTime বাংলাদেশের ঘড়ির সময়; আসল মুহূর্ত পেতে ৬ ঘণ্টা বিয়োগ।
      final DateTime instant = m.bdTime.subtract(bangladeshOffset);
      final tz.TZDateTime when = tz.TZDateTime.from(instant, _dhaka);
      if (!when.isAfter(now)) continue;

      try {
        await _schedule(m, when, mode);
      } on PlatformException {
        // ঠিক-সময়ের অনুমতি না থাকলে আনুমানিক সময়ে চেষ্টা।
        await _schedule(m, when, AndroidScheduleMode.inexactAllowWhileIdle);
      }
    }
  }

  Future<void> _schedule(
    ReminderMessage m,
    tz.TZDateTime when,
    AndroidScheduleMode mode,
  ) {
    return _plugin.zonedSchedule(
      id: m.id,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: mode,
      title: m.title,
      body: m.body,
    );
  }

  /// পরীক্ষা: [seconds] সেকেন্ড পরে একটি নোটিফিকেশন। অন্য রিমাইন্ডার অক্ষত থাকে।
  Future<void> scheduleTest({int seconds = 60}) async {
    await init();
    final bool canExact =
        (await _android?.canScheduleExactNotifications()) ?? false;
    final tz.TZDateTime when =
        tz.TZDateTime.now(_dhaka).add(Duration(seconds: seconds));

    Future<void> run(AndroidScheduleMode mode) {
      return _plugin.zonedSchedule(
        id: _testId,
        scheduledDate: when,
        notificationDetails: _details,
        androidScheduleMode: mode,
        title: ReminderTestStrings.notifTitle,
        body: ReminderTestStrings.notifBody,
      );
    }

    try {
      await run(canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle);
    } on PlatformException {
      await run(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  @override
  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAllPendingNotifications();
  }
}