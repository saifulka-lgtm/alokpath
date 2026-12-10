import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';

/// রিমাইন্ডার দেওয়া যায় এমন ওয়াক্ত (সূর্যোদয় বাদ)। ক্রমটি আইডি তৈরিতে কাজে লাগে।
const List<PrayerKind> kReminderKinds = <PrayerKind>[
  PrayerKind.fajr,
  PrayerKind.dhuhr,
  PrayerKind.asr,
  PrayerKind.maghrib,
  PrayerKind.isha,
];

/// একটি রিমাইন্ডার। time = বাংলাদেশের ঘড়ির সময় (UTC-চিহ্নিত DateTime)।
class ReminderItem {
  const ReminderItem({required this.id, required this.kind, required this.time});

  /// স্থির আইডি: ১০০০ + দিনের ক্রম × ১০ + ওয়াক্তের ক্রম।
  final int id;
  final PrayerKind kind;
  final DateTime time;
}

/// bdNow-এর পর থেকে আগামী [days] দিনের চালু-করা ওয়াক্তগুলোর তালিকা।
/// যে সময় পার হয়ে গেছে তা বাদ যায়। ফল সময়ের ক্রমে সাজানো।
List<ReminderItem> buildReminderPlan({
  required District district,
  required Set<PrayerKind> enabled,
  required DateTime bdNow,
  int days = 7,
  PrayerCalculator calculator = const PrayerCalculator(),
}) {
  final List<ReminderItem> items = <ReminderItem>[];
  for (int d = 0; d < days; d++) {
    final DayPrayerTimes times =
        calculator.timesFor(district, bdNow.add(Duration(days: d)));
    for (int i = 0; i < kReminderKinds.length; i++) {
      final PrayerKind kind = kReminderKinds[i];
      if (!enabled.contains(kind)) continue;
      final DateTime t = times.timeOf(kind);
      if (!t.isAfter(bdNow)) continue;
      items.add(ReminderItem(id: 1000 + d * 10 + i, kind: kind, time: t));
    }
  }
  return items;
}