/// কিবলা স্ক্রিনের বাংলা লেখা।
class QiblaStrings {
  const QiblaStrings._();

  static const String area = 'এলাকা';
  static const String directionTitle = 'কিবলার দিক';
  static const String fromNorth = 'উত্তর থেকে ঘড়ির কাঁটার দিকে';

  static const String howTo =
      'ফোন সমতলে ধরে রাখুন। চিত্রের ওপরের ছোট তীর আপনার ফোনের সামনের দিক। '
      'সবুজ তীর কিবলার দিকে ঘোরালে ফোনের সামনের দিক কিবলার দিকে।';
  static const String accuracyNote =
      'হিসাব এলাকার কেন্দ্রের আনুমানিক স্থানাঙ্কে করা, তাই আপনার সঠিক অবস্থান থেকে '
      'সামান্য ভিন্ন হতে পারে। কম্পাস চুম্বকীয় উত্তর দেখায়; বাংলাদেশে আসল উত্তরের '
      'সাথে ফারাক খুব কম বলে ধারণা (যাচাই হয়নি)। মসজিদের মিহরাব বা নির্ভরযোগ্য '
      'কম্পাসের সাথে মিলিয়ে নিন।';

  static const String verifyTip =
      'সবচেয়ে নিশ্চিত উপায়: কাছের মসজিদের মিহরাবের দিকে ফোন ধরে একবার মিলিয়ে নিন। '
      'ফোনের কম্পাস ধাতব জিনিস, চুম্বক ও ফোন-কভার দ্বারা প্রভাবিত হতে পারে। '
      'ফোনের সেন্সরে প্লাস-মাইনাস ৫ ডিগ্রি পর্যন্ত ফারাক থাকতে পারে, তাই সংখ্যা নিখুঁত ধরবেন না। '
      'সংখ্যা স্থির রাখতে কম্পাসের পাঠ নরম করে দেখানো হয়, তাই ঘুরলে দিক একটু দেরিতে বদলায়।';

  // কম্পাসের অবস্থা
  static const String checking = 'কম্পাস সেন্সর যাচাই হচ্ছে…';
  static const String unavailable =
      'এই ফোনে কম্পাস সেন্সর পাওয়া যায়নি। নিচের কোণ ও নির্দেশনা দেখে দিক ঠিক করুন।';
  static const String waiting = 'কম্পাসের সংকেত আসছে…';
  static const String facing = 'আপনি কিবলার দিকে মুখ করে আছেন';
  static const String turnRight = 'ডানে ঘুরুন';
  static const String turnLeft = 'বাঁয়ে ঘুরুন';
  static const String calibrate =
      'কম্পাস ঠিকমতো কাজ করছে না। ফোনকে ৮-এর মতো করে কয়েকবার ঘুরান এবং চুম্বক '
      'বা ধাতব জিনিস থেকে দূরে রাখুন।';

  /// সঠিকতার লেখা। যেমন "সঠিকতা ±৫°"।
  static String accuracy(String degrees) => 'সঠিকতা ±$degrees°';

  /// দিকচিত্রের চার দিকের সংক্ষিপ্ত নাম।
  static const String north = 'উ';
  static const String east = 'পূ';
  static const String south = 'দ';
  static const String west = 'প';

  /// ৮ দিকের নাম, উত্তর থেকে ঘড়ির কাঁটার ক্রমে।
  static const List<String> directions = <String>[
    'উত্তর',
    'উত্তর-পূর্ব',
    'পূর্ব',
    'দক্ষিণ-পূর্ব',
    'দক্ষিণ',
    'দক্ষিণ-পশ্চিম',
    'পশ্চিম',
    'উত্তর-পশ্চিম',
  ];
}