/// হিজরি ক্যালেন্ডারের বাংলা লেখা।
class HijriStrings {
  const HijriStrings._();

  static const String todayTitle = 'আজকের তারিখ';
  static const String hijriSuffix = 'হিজরি';
  static const String prevMonth = 'আগের মাস';
  static const String nextMonth = 'পরের মাস';

  static const String approxNote =
      'হিজরি তারিখ গাণিতিক হিসাবে আনুমানিক। বাংলাদেশে চাঁদ দেখার ঘোষণা অনুযায়ী '
      'তারিখ ১ দিন আগে-পরে হতে পারে। ইসলামিক ফাউন্ডেশনের ঘোষণা মিলিয়ে নিন।';

  static const String banglaSuffix = 'বঙ্গাব্দ';
  static const String legendGregorian = 'ইংরেজি';
  static const String legendBangla = 'বাংলা';
  static const String legendHijri = 'হিজরি';
  static const String banglaNote =
      'বাংলা তারিখ বাংলাদেশের জাতীয় পঞ্জিকা (২০১৯-এর সংশোধিত নিয়ম) অনুযায়ী। '
      'সরকারি ঘোষণার সাথে মেলানো এখনো বাকি।';

  /// বাংলা মাসের নাম (বৈশাখ থেকে চৈত্র)।
  static const List<String> banglaMonths = <String>[
    'বৈশাখ',
    'জ্যৈষ্ঠ',
    'আষাঢ়',
    'শ্রাবণ',
    'ভাদ্র',
    'আশ্বিন',
    'কার্তিক',
    'অগ্রহায়ণ',
    'পৌষ',
    'মাঘ',
    'ফাল্গুন',
    'চৈত্র',
  ];

  static const String adjustTitle = 'হিজরি তারিখ সমন্বয়';
  static const String adjustMinus = 'এক দিন কম';
  static const String adjustZero = 'স্বাভাবিক';
  static const String adjustPlus = 'এক দিন বেশি';
  static const String adjustNote =
      'ডিফল্ট "এক দিন কম"। বাছাইয়ের কারণ: ১৪৪৭ সালের রমজান বাংলাদেশে শুরু হয়েছে '
      '১৯ ফেব্রুয়ারি ২০২৬ (গাণিতিক হিসাবে ১৮ ফেব্রুয়ারি)। এটা মাত্র একটি মাসের '
      'উদাহরণ; প্রতি মাসে মিলবে কি না যাচাই হয়নি। চাঁদ দেখার ঘোষণার সাথে না মিললে বদলে নিন।';

  /// হিজরি মাসের নাম (প্রচলিত বানান, ইসলামিক ফাউন্ডেশনের সাথে মেলানো হয়নি)।
  static const List<String> hijriMonths = <String>[
    'মুহাররম',
    'সফর',
    'রবিউল আউয়াল',
    'রবিউস সানি',
    'জমাদিউল আউয়াল',
    'জমাদিউস সানি',
    'রজব',
    'শাবান',
    'রমজান',
    'শাওয়াল',
    'জিলকদ',
    'জিলহজ',
  ];

  static const List<String> gregorianMonths = <String>[
    'জানুয়ারি',
    'ফেব্রুয়ারি',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টেম্বর',
    'অক্টোবর',
    'নভেম্বর',
    'ডিসেম্বর',
  ];

  /// রবিবার থেকে শুরু।
  static const List<String> weekdays = <String>[
    'রবিবার',
    'সোমবার',
    'মঙ্গলবার',
    'বুধবার',
    'বৃহস্পতিবার',
    'শুক্রবার',
    'শনিবার',
  ];

  static const List<String> weekdaysShort = <String>[
    'রবি',
    'সোম',
    'মঙ্গল',
    'বুধ',
    'বৃহ',
    'শুক্র',
    'শনি',
  ];
}