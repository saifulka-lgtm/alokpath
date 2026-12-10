import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';

/// ইমাম সাহেবের দেওয়া ঢাকার ক্যালেন্ডার (ছবি থেকে হাতে তোলা, ২৫টি দিন) বনাম অ্যাপের হিসাব।
/// সময়: ফজর, সূর্যোদয়, যোহর, আসর, মাগরিব, ইশা (২৪ ঘণ্টার ঘড়ি)।
/// সূচির তথ্য ছবি পড়ে তোলা, তাই ভুল থাকলে সূচির দোষ হতে পারে। সীমা ২ মিনিট।
class _Row {
  const _Row(this.month, this.day, this.times);

  final int month;
  final int day;
  final String times;

  List<int> get minutes => times
      .split(' ')
      .map((String s) {
        final List<String> p = s.split(':');
        return int.parse(p[0]) * 60 + int.parse(p[1]);
      })
      .toList();
}

void main() {
  const PrayerCalculator calculator = PrayerCalculator();
  final District dhaka = districtById('dhaka');
  const int tolerance = 2;

  const List<_Row> table = <_Row>[
    _Row(1, 1, '05:20 06:41 12:03 15:47 17:24 18:43'),
    _Row(1, 15, '05:22 06:43 12:09 15:57 17:34 18:52'),
    _Row(2, 1, '05:22 06:39 12:13 16:09 17:46 19:02'),
    _Row(2, 15, '05:15 06:32 12:13 16:17 17:55 19:10'),
    _Row(3, 1, '05:05 06:21 12:12 16:23 18:03 19:16'),
    _Row(3, 15, '04:53 06:08 12:08 16:27 18:08 19:23'),
    _Row(4, 1, '04:35 05:51 12:03 16:30 18:15 19:30'),
    _Row(4, 15, '04:20 05:38 11:59 16:31 18:21 19:38'),
    _Row(5, 1, '04:04 05:25 11:56 16:32 18:28 19:48'),
    _Row(5, 15, '03:53 05:16 11:56 16:33 18:34 19:57'),
    _Row(6, 1, '03:45 05:11 11:57 16:36 18:43 20:08'),
    _Row(6, 15, '03:43 05:11 12:00 16:39 18:48 20:15'),
    _Row(7, 1, '03:47 05:15 12:03 16:43 18:51 20:17'),
    _Row(7, 15, '03:54 05:20 12:05 16:44 18:49 20:14'),
    _Row(8, 1, '04:05 05:28 12:06 16:43 18:42 20:04'),
    _Row(8, 15, '04:14 05:34 12:04 16:38 18:33 19:52'),
    _Row(9, 1, '04:23 05:40 11:59 16:29 18:18 19:34'),
    _Row(9, 15, '04:28 05:45 11:55 16:19 18:03 19:18'),
    _Row(10, 1, '04:35 05:50 11:49 16:06 17:47 19:01'),
    _Row(10, 15, '04:40 05:55 11:45 15:55 17:34 18:48'),
    _Row(11, 1, '04:47 06:04 11:43 15:43 17:20 18:36'),
    _Row(11, 15, '04:55 06:13 11:44 15:37 17:14 18:31'),
    _Row(12, 1, '05:04 06:24 11:48 15:35 17:12 18:30'),
    _Row(12, 4, '05:06 06:26 11:49 15:35 17:12 18:31'),
    _Row(12, 15, '05:12 06:33 11:54 15:38 17:15 18:34'),
  ];

  const List<PrayerKind> kinds = <PrayerKind>[
    PrayerKind.fajr,
    PrayerKind.sunrise,
    PrayerKind.dhuhr,
    PrayerKind.asr,
    PrayerKind.maghrib,
    PrayerKind.isha,
  ];

  test('ঢাকা: অ্যাপের ছয় সময় ইমাম সাহেবের সূচির ২ মিনিটের মধ্যে', () {
    final List<String> bad = <String>[];
    for (final _Row row in table) {
      final DayPrayerTimes t =
          calculator.timesFor(dhaka, DateTime.utc(2026, row.month, row.day));
      final List<int> want = row.minutes;
      for (int i = 0; i < kinds.length; i++) {
        final DateTime got = t.timeOf(kinds[i]);
        final int gotMin = got.hour * 60 + got.minute;
        final int diff = gotMin - want[i];
        if (diff.abs() > tolerance) {
          bad.add('${row.day}/${row.month} ${kinds[i].name}: অ্যাপ $gotMin, সূচি ${want[i]} (ফারাক $diff)');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('সাহরীর শেষ ফজরের ১ মিনিট আগে; যোহর ও মাগরিবে নিরাপত্তা-সময় আছে', () {
    final DayPrayerTimes t = calculator.timesFor(dhaka, DateTime.utc(2026, 12, 4));
    expect(
      t.timeOf(PrayerKind.fajr).difference(t.sahriEnd),
      const Duration(minutes: 1),
    );
    expect(
      t.timeOf(PrayerKind.maghrib).difference(t.sunset),
      const Duration(minutes: 2),
    );
  });

  test('নিষিদ্ধ তিন সময়: ১৫ মিনিট, ৫ মিনিট, ১৫ মিনিট', () {
    final DayPrayerTimes t = calculator.timesFor(dhaka, DateTime.utc(2026, 12, 4));
    final List<ForbiddenWindow> w = forbiddenWindows(t);

    expect(w.length, 3);
    expect(w[0].end.difference(w[0].start), const Duration(minutes: 15));
    expect(w[0].start, t.timeOf(PrayerKind.sunrise));
    expect(w[1].end.difference(w[1].start), const Duration(minutes: 5));
    expect(w[1].end, t.timeOf(PrayerKind.dhuhr));
    expect(w[2].end.difference(w[2].start), const Duration(minutes: 15));
    expect(w[2].end, t.sunset);
  });

  test('এখন নিষিদ্ধ সময়ে পড়লে activeForbidden সেটি দেয়, নইলে null', () {
    final DayPrayerTimes t = calculator.timesFor(dhaka, DateTime.utc(2026, 12, 4));
    final List<ForbiddenWindow> w = forbiddenWindows(t);
    final DateTime sunrise = t.timeOf(PrayerKind.sunrise);

    expect(activeForbidden(w, sunrise.add(const Duration(minutes: 5)))?.kind,
        ForbiddenKind.afterSunrise);
    expect(activeForbidden(w, sunrise), isNotNull);
    expect(activeForbidden(w, sunrise.add(const Duration(minutes: 15))), isNull);
    expect(activeForbidden(w, t.timeOf(PrayerKind.asr)), isNull);
  });
}
