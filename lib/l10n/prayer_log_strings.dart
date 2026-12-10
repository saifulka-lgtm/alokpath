/// নামাজের হিসাবের বাংলা লেখা।
class PrayerLogStrings {
  const PrayerLogStrings._();

  static const String title = 'নামাজের হিসাব';
  static const String intro =
      'আজ ও গত ৬ দিনে কোন ওয়াক্ত পড়েছেন তা নিজের জন্য চিহ্নিত করে রাখুন। '
      'এটি শুধু আপনার নিজের হিসাব, ফোনেই থাকে, কোথাও পাঠানো হয় না।';
  static const String weekTotal = 'গত ৭ দিনে';
  static const String today = 'আজ';
  static const String yesterday = 'গতকাল';

  /// Salah.values-এর ক্রম অনুযায়ী: ফজর, যোহর, আসর, মাগরিব, এশা।
  static const List<String> names = <String>[
    'ফজর',
    'যোহর',
    'আসর',
    'মাগরিব',
    'এশা',
  ];
}