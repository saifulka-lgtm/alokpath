// ইসলামিক দিবসের তালিকা ও আগামী তারিখ বের করার হিসাব।
import 'package:alokpath/features/hijri/domain/hijri_calendar.dart';

/// একটি দিবস: হিজরি মাস (১–১২) ও দিন।
class IslamicDay {
  const IslamicDay(this.id, this.name, this.month, this.day);

  final String id;
  final String name;
  final int month;
  final int day;
}

/// শুধু সর্বসম্মত তারিখ। মতভেদের দিবস ইমামের পর্যালোচনার আগে যোগ হবে না।
const List<IslamicDay> islamicDays = <IslamicDay>[
  IslamicDay('hijri-new-year', 'হিজরি নববর্ষ (১ মুহাররম)', 1, 1),
  IslamicDay('ashura', 'আশুরা (১০ মুহাররম)', 1, 10),
  IslamicDay('ramadan-start', 'রমজানের প্রথম দিন (১ রমজান)', 9, 1),
  IslamicDay('eid-fitr', 'ঈদুল ফিতর (১ শাওয়াল)', 10, 1),
  IslamicDay('arafah', 'আরাফার দিন (৯ জিলহজ)', 12, 9),
  IslamicDay('eid-adha', 'ঈদুল আজহা (১০ জিলহজ)', 12, 10),
];

/// আজ বা আজকের পরের প্রথম যে তারিখে দিবসটি পড়ে (UTC-চিহ্নিত)। না পেলে null।
DateTime? nextOccurrence(IslamicDay d, DateTime today, {int adjustDays = 0}) {
  final DateTime start = DateTime.utc(today.year, today.month, today.day);
  for (int i = 0; i <= 400; i++) {
    final DateTime c = start.add(Duration(days: i));
    final HijriDate h = hijriFromGregorian(c, adjustDays: adjustDays);
    if (h.month == d.month && h.day == d.day) return c;
  }
  return null;
}

/// তালিকার একটি সারি: দিবস, আগামী তারিখ, আর কত দিন।
class UpcomingDay {
  const UpcomingDay(this.day, this.date, this.daysLeft);

  final IslamicDay day;
  final DateTime date;
  final int daysLeft;
}

/// সব দিবস, যেটি আগে আসবে সেটি আগে।
List<UpcomingDay> upcomingDays(DateTime today, {int adjustDays = 0}) {
  final DateTime start = DateTime.utc(today.year, today.month, today.day);
  final List<UpcomingDay> list = <UpcomingDay>[];
  for (final IslamicDay d in islamicDays) {
    final DateTime? n = nextOccurrence(d, today, adjustDays: adjustDays);
    if (n != null) {
      list.add(UpcomingDay(d, n, n.difference(start).inDays));
    }
  }
  list.sort((UpcomingDay a, UpcomingDay b) => a.date.compareTo(b.date));
  return list;
}