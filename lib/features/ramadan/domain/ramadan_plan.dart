import 'package:alokpath/features/hijri/domain/hijri_calendar.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';

/// সেহরির শেষ সময়ের কত মিনিট আগে রিমাইন্ডার আসবে।
const int sehriReminderLeadMinutes = 15;

/// তালিকায় কত রোজা দেখানো হবে (চাঁদ দেখায় ২৯ হলে শেষটি বাদ)।
const int ramadanLengthDays = 30;

/// হাতে বেছে নেওয়া প্রথম রোজা, হিজরি হিসাবের কত দিনের মধ্যে থাকলে গ্রহণযোগ্য।
const int manualStartToleranceDays = 5;

/// একটি রোজার দিন। সব সময় বাংলাদেশের ঘড়ির (UTC-চিহ্নিত DateTime)।
class RamadanDay {
  const RamadanDay({
    required this.number,
    required this.date,
    required this.sehriEnd,
    required this.iftar,
  });

  /// ১ থেকে।
  final int number;

  /// দিনের তারিখ (মধ্যরাত, UTC-চিহ্নিত)।
  final DateTime date;
  final DateTime sehriEnd;
  final DateTime iftar;
}

/// হিজরি হিসাব অনুযায়ী আসন্ন (বা চলমান) রমজানের প্রথম রোজার তারিখ।
DateTime ramadanStartAuto({
  required DateTime bdToday,
  required int hijriAdjust,
}) {
  final DateTime today = DateTime.utc(bdToday.year, bdToday.month, bdToday.day);
  final HijriDate h = hijriFromGregorian(today, adjustDays: hijriAdjust);
  // রমজান পার হয়ে গেলে পরের বছরের রমজান।
  final int targetYear = h.month > 9 ? h.year + 1 : h.year;

  final DateTime from = today.subtract(const Duration(days: 40));
  for (int i = 0; i < 500; i++) {
    final DateTime d = from.add(Duration(days: i));
    final HijriDate x = hijriFromGregorian(d, adjustDays: hijriAdjust);
    if (x.year == targetYear && x.month == 9 && x.day == 1) return d;
  }
  return today;
}

/// প্রথম রোজা: হাতে বেছে নেওয়া তারিখ হিজরি হিসাবের কাছাকাছি হলে তা, নইলে হিসাবের তারিখ।
DateTime ramadanStart({
  required DateTime bdToday,
  required int hijriAdjust,
  DateTime? manual,
}) {
  final DateTime auto = ramadanStartAuto(bdToday: bdToday, hijriAdjust: hijriAdjust);
  if (manual != null) {
    final DateTime m = DateTime.utc(manual.year, manual.month, manual.day);
    if (m.difference(auto).inDays.abs() <= manualStartToleranceDays) {
      return m;
    }
  }
  return auto;
}

/// প্রথম রোজা থেকে ৩০ দিনের সেহরি-ইফতারের তালিকা।
/// সেহরির শেষ = ফজর − সমন্বয় মিনিট। ইফতার = মাগরিব (সূর্যাস্তের হিসাব)।
List<RamadanDay> buildRamadanDays({
  required District district,
  required DateTime start,
  required int sehriMarginMinutes,
  PrayerCalculator calculator = const PrayerCalculator(),
  int count = ramadanLengthDays,
}) {
  final DateTime first = DateTime.utc(start.year, start.month, start.day);
  return <RamadanDay>[
    for (int i = 0; i < count; i++)
      () {
        final DateTime date = first.add(Duration(days: i));
        final DayPrayerTimes t = calculator.timesFor(district, date);
        return RamadanDay(
          number: i + 1,
          date: date,
          sehriEnd: t
              .timeOf(PrayerKind.fajr)
              .subtract(Duration(minutes: sehriMarginMinutes)),
          iftar: t.timeOf(PrayerKind.maghrib),
        );
      }(),
  ];
}

enum RamadanEvent { sehri, iftar }

/// একটি রমজানের রিমাইন্ডার। time = রিমাইন্ডারের সময়, eventTime = সেহরি/ইফতারের সময়।
class RamadanReminderItem {
  const RamadanReminderItem({
    required this.id,
    required this.event,
    required this.time,
    required this.eventTime,
  });

  /// স্থির আইডি: ২০০০ + দিনের ক্রম × ১০ + (সেহরি ০, ইফতার ১)।
  final int id;
  final RamadanEvent event;
  final DateTime time;
  final DateTime eventTime;
}

/// bdNow থেকে আগামী [horizonDays] দিনের মধ্যে পড়া সেহরি/ইফতারের রিমাইন্ডার।
/// পার হয়ে যাওয়া সময় বাদ। ফল সময়ের ক্রমে সাজানো।
List<RamadanReminderItem> buildRamadanReminders({
  required List<RamadanDay> days,
  required DateTime bdNow,
  required bool sehri,
  required bool iftar,
  int horizonDays = 7,
}) {
  final DateTime today = DateTime.utc(bdNow.year, bdNow.month, bdNow.day);
  final List<RamadanReminderItem> items = <RamadanReminderItem>[];

  for (final RamadanDay day in days) {
    final int offset = day.date.difference(today).inDays;
    if (offset < 0 || offset >= horizonDays) continue;

    if (sehri) {
      final DateTime t =
          day.sehriEnd.subtract(const Duration(minutes: sehriReminderLeadMinutes));
      if (t.isAfter(bdNow)) {
        items.add(RamadanReminderItem(
          id: 2000 + offset * 10,
          event: RamadanEvent.sehri,
          time: t,
          eventTime: day.sehriEnd,
        ));
      }
    }
    if (iftar && day.iftar.isAfter(bdNow)) {
      items.add(RamadanReminderItem(
        id: 2000 + offset * 10 + 1,
        event: RamadanEvent.iftar,
        time: day.iftar,
        eventTime: day.iftar,
      ));
    }
  }

  items.sort((RamadanReminderItem a, RamadanReminderItem b) => a.time.compareTo(b.time));
  return items;
}