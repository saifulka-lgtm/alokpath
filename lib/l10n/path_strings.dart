/// "আমার পথ" ও ভাবনার খাতার বাংলা লেখা।
class PathStrings {
  const PathStrings._();

  static const String title = 'আমার পথ';
  static const String intro =
      'ছোট ছোট অভ্যাসই জীবন বদলায়। নিজের জন্য সর্বোচ্চ তিনটি ছোট অভ্যাস বেছে নিন। '
      'ছুটে গেলে চিন্তা নেই, আবার শুরু করুন। এটি শুধু আপনার নিজের জন্য, '
      'ফোনেই থাকে, কোথাও পাঠানো হয় না।';

  static const String pickTitle = 'আপনার অভ্যাস বেছে নিন';
  static const String pickHint = 'কম হলে ধরে রাখা সহজ। এক থেকে তিনটি বেছে নিন।';
  static const String customHint = 'নিজের একটি অভ্যাস লিখুন';
  static const String addCustom = 'যোগ করুন';
  static const String save = 'সংরক্ষণ করুন';
  static const String edit = 'অভ্যাস বদলান';
  static const String cancel = 'থাক';

  static const String todayTitle = 'আজকের অভ্যাস';
  static const String weeklyTitle = 'এই সপ্তাহের ভাবনা';
  static const String writeAbout = 'এই নিয়ে লিখুন';
  static const String openJournal = 'ভাবনার খাতা';

  static String selectedCount(String n) => 'বেছেছেন: $n/৩';
  static String progress(String done, String total) => 'আজ: $done/$total';
  static String khatamLine(String done) => 'খতম: পড়া হয়েছে $done/৩০ পারা';

  /// বাছাইয়ের জন্য তৈরি অভ্যাস।
  static const List<String> presets = <String>[
    'কুরআন থেকে কিছু পড়া',
    'সময়মতো নামাযের চেষ্টা',
    'কারো একটু উপকার করা',
    'পরিবারের সাথে সময় কাটানো',
    'কিছু দান করা',
    'শুকরিয়ার কথা লেখা',
    'ঘুমের আগে দিনটা নিয়ে ভাবা',
    'একটু হাঁটা বা ব্যায়াম',
  ];

  /// সাপ্তাহিক প্রশ্ন। প্রতি সপ্তাহে একটি, ঘুরে ঘুরে।
  static const List<String> prompts = <String>[
    'এই সপ্তাহে কোন ছোট ভালো কাজটা করে মনে ভালো লেগেছে?',
    'এই সপ্তাহে কোন বিষয়ে আপনি কৃতজ্ঞ?',
    'কোন অভ্যাসটা এই সপ্তাহে সহজ লেগেছে, আর কোনটা কঠিন?',
    'আগামী সপ্তাহে কোন একটা ছোট কাজ আরও ভালোভাবে করতে চান?',
    'এই সপ্তাহে কার সাথে ভালো ব্যবহার করতে পেরেছেন?',
    'কোন বিষয়টা মনে খচখচ করছে, যা ঠিক করা যায়?',
    'এই সপ্তাহে নিজের জন্য কী করেছেন যা আপনাকে শান্তি দিয়েছে?',
    'কোন বিষয়ে এই সপ্তাহে ধৈর্য ধরতে পেরেছেন?',
  ];

  // ভাবনার খাতা
  static const String journalTitle = 'ভাবনার খাতা';
  static const String journalPrivate =
      'এই লেখা শুধু আপনার ফোনে থাকে, ব্যাকআপেও যায় না। মন খুব ভারী লাগলে '
      'নিজের বিশ্বাসের কারো সাথে বা চিকিৎসকের সাথে কথা বলুন।';
  static const String journalHint = 'এখানে লিখুন…';
  static const String journalSave = 'খাতায় রাখুন';
  static const String journalEmpty = 'এখনো কিছু লেখা হয়নি।';
  static const String journalDelete = 'মুছুন';
}