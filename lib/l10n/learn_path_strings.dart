/// "ধাপে ধাপে শিখুন" অংশের বাংলা লেখা।
class LearnPathStrings {
  const LearnPathStrings._();

  static const String cardTitle = 'ধাপে ধাপে শিখুন';
  static const String cardSubtitle = 'পাঠের ক্রমে হরফ ও হরকত, প্রতিটির অনুশীলনসহ';

  static String intro(String percent) =>
      'পাঠগুলো ক্রমানুসারে সাজানো। প্রতিটি পাঠ দেখে অনুশীলন করুন; '
      '$percent% বা তার বেশি ঠিক হলে পাঠ সম্পন্ন হবে।';

  static const String methodNote =
      'পাঠের ক্রম নূরানী পদ্ধতির অনুসরণে সাজানো (প্রবর্তক: ক্বারী বেলায়েত হুসাইন)। '
      'এটি অনুসৃত পদ্ধতির উল্লেখ মাত্র; এখনো কোনো আলেমের পর্যালোচনা পায়নি। '
      'হরফের ভাগ ও ক্রম যাচাই বাকি।';

  static String progress(String done, String total) => 'সম্পন্ন: $done / $total';

  static const String practice = 'অনুশীলন করুন';
  static const String completed = 'সম্পন্ন';
}