/// "ছোট সূরা শিখুন" অংশের বাংলা লেখা।
class ShortSurahStrings {
  const ShortSurahStrings._();

  static const String cardTitle = 'ছোট সূরা শিখুন';
  static const String cardSubtitle = 'ফাতিহা ও শেষের ছোট সূরাগুলো, মুখস্থের হিসাবসহ';

  static const String intro =
      'সূরায় চাপলে আরবি ও অনুবাদসহ পড়তে পারবেন। মুখস্থ হলে ডানের চিহ্নে চেপে '
      'নিজের হিসাব রাখুন।';

  static const String note =
      'সূরার ক্রম নূরানী পদ্ধতির বইয়ের ক্রম অনুসরণে সাজানো (প্রবর্তক: ক্বারী '
      'বেলায়েত হুসাইন)। তালিকা ও ক্রম এখনো ইমাম সাহেবের যাচাই বাকি। '
      '"মুখস্থ" চিহ্ন আপনার নিজের হিসাব; অ্যাপ এটি যাচাই করে না।';

  static String progress(String done, String total) => 'মুখস্থ: $done / $total';

  static const String markTooltip = 'মুখস্থ হয়েছে বলে চিহ্নিত করুন';
  static const String unmarkTooltip = 'মুখস্থ চিহ্ন তুলে নিন';

  static const String empty = 'সূরার তালিকা এখন পাওয়া যাচ্ছে না।';
}