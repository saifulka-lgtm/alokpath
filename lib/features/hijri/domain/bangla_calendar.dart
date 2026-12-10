/// একটি বাংলা (বঙ্গাব্দ) তারিখ।
class BanglaDate {
  const BanglaDate(this.year, this.month, this.day);

  final int year;

  /// ১ (বৈশাখ) থেকে ১২ (চৈত্র)।
  final int month;
  final int day;

  @override
  bool operator ==(Object other) {
    return other is BanglaDate &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

bool _isLeap(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

/// বাংলাদেশের জাতীয় পঞ্জিকা (২০১৯-এর সংশোধিত নিয়ম): নববর্ষ ১৪ এপ্রিল;
/// প্রথম ৬ মাস ৩১ দিন, পরের ৫ মাস ৩০ দিন, ফাল্গুন ২৯ দিন (ইংরেজি লিপ ইয়ারে ৩০)।
/// বছর = ইংরেজি বছর − ৫৯৩ (নববর্ষের পর)। মাঝরাতে তারিখ বদলায় ধরা হয়েছে।
/// উৎস: উইকিপিডিয়া "Bangladeshi national calendar" (সরকারি ঘোষণার সাথে মেলানো বাকি)।
BanglaDate banglaFromGregorian(DateTime date) {
  final DateTime d = DateTime.utc(date.year, date.month, date.day);
  int startYear = d.year;
  if (d.isBefore(DateTime.utc(startYear, 4, 14))) startYear -= 1;
  final DateTime start = DateTime.utc(startYear, 4, 14);
  int offset = d.difference(start).inDays;

  final List<int> lengths = <int>[
    31, 31, 31, 31, 31, 31, // বৈশাখ–আশ্বিন
    30, 30, 30, 30, // কার্তিক–মাঘ
    _isLeap(startYear + 1) ? 30 : 29, // ফাল্গুন
    30, // চৈত্র
  ];

  int month = 0;
  while (month < 11 && offset >= lengths[month]) {
    offset -= lengths[month];
    month++;
  }
  return BanglaDate(startYear - 593, month + 1, offset + 1);
}
