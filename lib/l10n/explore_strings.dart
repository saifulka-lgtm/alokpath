import 'package:alokpath/core/bn_format.dart';

/// "আরও জানুন" অংশের বাংলা লেখা।
class ExploreStrings {
  const ExploreStrings._();

  static const String title = 'আরও জানুন';
  static const String recentTitle = 'সম্প্রতি দেখেছেন';
  static const String intro =
      'কুরআনের আয়াত, নবীদের নাম ও আল্লাহর নাম জানুন, আর কুইজে নিজেকে যাচাই করুন। '
      'আয়াতের পাঠ কুরআনের ডেটা থেকে আসে; এখানে কোনো ব্যাখ্যা বা মাসআলা নেই।';

  static const String pendingBanner =
      'যাচাই বাকি: এই তালিকা সংকলকের বাছাই করা; কোনো আলেম এখনো দেখেননি। '
      'আয়াতের পাঠ কুরআনের ডেটা থেকে এসেছে, কোনো ব্যাখ্যা যোগ করা হয়নি।';

  static const String quizTitle = 'সূরা কুইজ';
  static const String quizSub = 'সূরার নাম, ক্রম ও আয়াত সংখ্যা চিনুন';

  static const String topicsTitle = 'বিষয়ভিত্তিক আয়াত';
  static const String topicsSub = 'সবর, শুকরিয়া, তাওবা ও আরও বিষয়ে কুরআনের আয়াত';
  static const String topicsIntro =
      'একটি বিষয় বেছে নিন; সে বিষয়ে কুরআনের কিছু আয়াত দেখতে পাবেন।';

  static const String prophetsTitle = 'কুরআনে নবীগণ';
  static const String prophetsSub = '২৫ জন নবীর নাম ও কুরআনের সূত্র';
  static const String prophetsIntro =
      'প্রতিটি নবীর নামের পাশে কুরআনের একটি আয়াত দেওয়া আছে, যেখানে তাঁর নাম এসেছে। '
      'অন্য আয়াতেও তাঁদের উল্লেখ আছে।';

  static const String namesTitle = 'আল্লাহর ৯৯ নাম';
  static const String namesSub = 'আরবি, বাংলা উচ্চারণ ও ছোট অর্থসহ';
  static const String namesIntro =
      'আল্লাহর নামের প্রচলিত ৯৯টির তালিকা। তালিকা ও অর্থ নিয়ে আলেমদের মধ্যে '
      'কিছু ভিন্নতা থাকতে পারে।';

  static const String readingTitle = 'পাঠের তালিকা';
  static const String readingSub = 'আয়াতুল কুরসি, তিন কুল, কুরআনের দুআ ও আরও';
  static const String readingIntro =
      'পরিচিত আয়াত ও সূরার সাজানো তালিকা। একটি বেছে নিলে কুরআনের ডেটা থেকে '
      'আরবি ও অনুবাদ দেখতে পাবেন। এখানে কোনো ফজিলত বা ব্যাখ্যা নেই।';

  static String countLabel(int n) => '${toBnDigits('$n')}টি আয়াত';

    // কুইজ
  static String qNameOf(int n) =>
      'কুরআনের ${toBnDigits('$n')} নম্বর সূরার নাম কী?';
  static String qNumberOf(String name) => 'সূরা $name কুরআনের কত নম্বর সূরা?';
  static String qVerseCount(String name) => 'সূরা $name-এ কয়টি আয়াত আছে?';

  static String progress(int i, int n) =>
      'প্রশ্ন ${toBnDigits('$i')} / ${toBnDigits('$n')}';
  static const String correct = 'সঠিক!';
  static String wrong(String answer) => 'ভুল। সঠিক উত্তর: $answer';
  static const String next = 'পরের প্রশ্ন';
  static const String finish = 'ফল দেখুন';
  static String score(int s, int n) =>
      'আপনার স্কোর: ${toBnDigits('$s')} / ${toBnDigits('$n')}';
  static const String restart = 'আবার খেলুন';
  static String bestScore(int s, int n) =>
      'সেরা স্কোর: ${toBnDigits('$s')} / ${toBnDigits('$n')}';
  static const String newBest = 'নতুন সেরা স্কোর!';
}