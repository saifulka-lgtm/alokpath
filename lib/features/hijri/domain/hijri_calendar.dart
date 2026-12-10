/// একটি হিজরি তারিখ।
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;

  /// ১ (মুহাররম) থেকে ১২ (জিলহজ)।
  final int month;
  final int day;

  @override
  bool operator ==(Object other) {
    return other is HijriDate &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

/// গ্রেগরিয়ান তারিখ (শুধু বছর-মাস-দিন ব্যবহার হয়) থেকে আনুমানিক হিজরি তারিখ।
///
/// গাণিতিক (tabular) হিসাব। বাংলাদেশে চাঁদ দেখার ঘোষণায় আসল তারিখ ঠিক হয়,
/// তাই [adjustDays] দিয়ে ১ দিন কম/বেশি করা যায়:
/// ফল = গাণিতিক হিসাব (তারিখ + adjustDays)।
HijriDate hijriFromGregorian(DateTime date, {int adjustDays = 0}) {
  final DateTime shifted = DateTime.utc(date.year, date.month, date.day)
      .add(Duration(days: adjustDays));
  return _tabular(shifted.year, shifted.month, shifted.day);
}

int _julianDay(int y, int m, int d) {
  final int a = (14 - m) ~/ 12;
  final int yy = y + 4800 - a;
  final int mm = m + 12 * a - 3;
  return d +
      (153 * mm + 2) ~/ 5 +
      365 * yy +
      yy ~/ 4 -
      yy ~/ 100 +
      yy ~/ 400 -
      32045;
}

HijriDate _tabular(int y, int m, int d) {
  int l = _julianDay(y, m, d) - 1948440 + 10632;
  final int n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final int month = (24 * l) ~/ 709;
  final int day = l - (709 * month) ~/ 24;
  final int year = 30 * n + j - 30;
  return HijriDate(year, month, day);
}