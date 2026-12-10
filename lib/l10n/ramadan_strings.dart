/// রমজান প্ল্যানার ও সূর্যাস্তের বাংলা লেখা।
class RamadanStrings {
  const RamadanStrings._();

  static const String sunset = 'সূর্যাস্ত';

  static const String startTitle = 'প্রথম রোজা';
  static const String startAuto = 'আনুমানিক (হিজরি হিসাব)';
  static const String startManual = 'আপনার বেছে নেওয়া তারিখ';
  static const String setStart = 'তারিখ ঠিক করুন';
  static const String resetStart = 'স্বয়ংক্রিয় হিসাব';
  static const String pickerHelp = 'চাঁদ দেখার ঘোষণা অনুযায়ী প্রথম রোজা বেছে নিন';

  static const String approxNote =
      'সময়গুলো গাণিতিক হিসাবে আনুমানিক এবং এখনও যাচাই করা হয়নি। রোজা ২৯ বা ৩০টি হতে '
      'পারে এবং শুরুর তারিখ চাঁদ দেখার ঘোষণার উপর নির্ভর করে। ইফতার মাগরিবের (সূর্যাস্ত) '
      'হিসাবে ধরা। ইসলামিক ফাউন্ডেশনের সময়সূচি ও স্থানীয় মসজিদের সাথে মিলিয়ে নিন।';

  static const String todayTitle = 'আজকের সেহরি ও ইফতার';
  static const String sehriEnd = 'সেহরির শেষ';
  static const String iftar = 'ইফতার';

  static String roza(String number) => 'আজ $numberতম রোজা';
  static String startsIn(String days) => 'রমজান শুরু হতে আর $days দিন বাকি';

  static const String marginTitle = 'সেহরির শেষ সময়ের সমন্বয়';
  static const String marginZero = 'ফজরের সময়েই';
  static String marginMinutes(String minutes) => '$minutes মিনিট আগে';
  static const String marginNote =
      'বাংলাদেশের ছাপা সময়সূচিতে সেহরির শেষ সময় ফজরের কয়েক মিনিট আগে ধরা হয় বলে ধারণা। '
      'কত মিনিট, তা যাচাই করা হয়নি। ইসলামিক ফাউন্ডেশনের তালিকা দেখে মিলিয়ে নিন।';

  static const String remindersTitle = 'রমজানের রিমাইন্ডার';
  static const String sehriReminder = 'সেহরি শেষের ১৫ মিনিট আগে';
  static const String iftarReminder = 'ইফতারের সময়';
  static const String remindersNote =
      'রমজানের দিনগুলোতেই কাজ করে। রিমাইন্ডার পরের ৭ দিনের জন্য সাজে, তাই অন্তত '
      'সপ্তাহে একবার অ্যাপ খুলুন।';

  static const String listTitle = 'রোজার সময়সূচি';
  static const String sehriShort = 'সেহরি শেষ';

  // নোটিফিকেশন
  static const String sehriNotifTitle = 'সেহরির শেষ সময় ঘনিয়ে এসেছে';
  static String sehriNotifBody(String clock) => 'সেহরির শেষ সময়: $clock (১৫ মিনিট বাকি)';
  static const String iftarNotifTitle = 'ইফতারের সময় হয়েছে';
  static String iftarNotifBody(String area, String clock) => 'ইফতার • $area, $clock';
}