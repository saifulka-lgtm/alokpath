/// "কুরআন শেখা" অংশের বাংলা লেখা।
class LearnStrings {
  const LearnStrings._();

  static const String title = 'কুরআন শেখা';

  static const String reviewBanner =
      'যাচাই বাকি: এই পাঠগুলো এখনো কোনো আলেম বা ইমামের পর্যালোচনা পায়নি। '
      'হরফের নাম ও উচ্চারণ একজন শিক্ষকের কাছ থেকে মিলিয়ে নিন।';
  static const String audioNote =
      'অডিও: শুদ্ধ রেকর্ডিং পাওয়া ও যাচাই হওয়ার পর যোগ হবে। '
      'ততদিন উচ্চারণ শিক্ষকের কাছ থেকে শিখুন।';

  static const String lettersTitle = 'আরবি হরফ';
  static const String lettersSubtitle = '২৯টি হরফের নাম ও রূপ';
  static const String harakatTitle = 'হরকত (জবর, জের, পেশ)';
  static const String harakatSubtitle = 'হরফের ওপর-নিচের চিহ্ন';
  static const String quizTitle = 'অনুশীলন';
  static const String quizSubtitle = 'হরফ ও হরকত চেনার ছোট পরীক্ষা';

  static const String lettersHint = 'কোনো হরফে চাপলে তার নাম ও আলাদা রূপগুলো দেখা যাবে।';
  static const String formIsolated = 'আলাদা';
  static const String formInitial = 'শুরুতে';
  static const String formMedial = 'মাঝে';
  static const String formFinal = 'শেষে';
  static const String noJoinNote =
      'এই হরফ পরের হরফের সাথে জোড়া লাগে না, তাই শুরু ও মাঝের আলাদা রূপ নেই।';

  static const String harakatIntro =
      'হরকত হলো আরবি হরফের ওপরে বা নিচে বসা ছোট চিহ্ন। এগুলো বলে দেয় হরফটি কীভাবে '
      'পড়তে হবে। নিচে প্রতিটি চিহ্ন “ب” হরফের ওপর দেখানো হয়েছে।';

  static const String quizLetterPrompt = 'এই হরফটির নাম কী?';
  static const String quizMarkPrompt = 'এই চিহ্নটির নাম কী?';
  static const String correct = 'সঠিক!';
  static const String wrongPrefix = 'ভুল। সঠিক উত্তর:';
  static const String next = 'পরের প্রশ্ন';
  static const String finish = 'ফল দেখুন';
  static const String again = 'আবার চেষ্টা করুন';

  static String questionOf(String n, String total) => 'প্রশ্ন $n / $total';
  static String score(String s, String total) => 'আপনার স্কোর: $s / $total';
}