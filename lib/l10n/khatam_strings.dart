/// খতম পরিকল্পনার বাংলা লেখা।
class KhatamStrings {
  const KhatamStrings._();

  static const String title = 'খতম পরিকল্পনা';
  static const String intro =
      'কত দিনে কুরআন একবার পড়ে শেষ করতে চান, বেছে নিন। প্রতিদিন কত পারা পড়লেন '
      'তা নিজে গুনে রাখুন। এটি শুধু আপনার নিজের হিসাব, ফোনেই থাকে, কোথাও পাঠানো হয় না।';
  static const String pick = 'কত দিনে শেষ করতে চান?';
  static const String done = 'পড়া হয়েছে';
  static const String juz = 'পারা';
  static const String onTrack = 'লক্ষ্যের সাথে ঠিক আছেন।';
  static const String finished = 'খতম সম্পূর্ণ হয়েছে।';
  static const String pastEnd =
      'নির্ধারিত সময় পার হয়ে গেছে। চাইলে চালিয়ে যান, বা নতুন করে শুরু করুন।';
  static const String restart = 'নতুন করে শুরু';
  static const String confirmTitle = 'নতুন করে শুরু করবেন?';
  static const String confirmBody =
      'এখনকার পরিকল্পনা ও পড়া পারার হিসাব মুছে যাবে।';
  static const String yes = 'হ্যাঁ, মুছে নতুন করুন';
  static const String no = 'না';
  static const String plus = 'এক পারা যোগ';
  static const String minus = 'এক পারা কমান';

  static String option(String days) => '$days দিনে';
  static String dayLine(String n, String total) => 'দিন $n / $total';
  static String doneLine(String d) => '$done: $d / ৩০ $juz';
  static String paceDaily() => 'গড়ে প্রতিদিন ১ পারা';
  static String paceEvery(String n) => 'গড়ে প্রতি $n দিনে ১ পারা';
  static String behind(String target, String gap) =>
      'আজ পর্যন্ত লক্ষ্য $target পারা। আপনি $gap পারা পিছিয়ে আছেন — ধীরে ধীরে পুষিয়ে নিন।';
}