/// অ্যাপের সব বাংলা লেখা এক জায়গায়।
/// পরে অন্য ভাষা যোগ করার সময় এই ফাইল থেকেই শুরু করব।
class AppStrings {
  AppStrings._();

  static const String appName = 'আলোকপথ';
  static const String tagline = 'ইসলামের আলো, জীবনের পথ।';

  // নিচের ট্যাবের নাম
  static const String tabPrayer = 'নামাজ';
  static const String tabQuran = 'কুরআন';
  static const String tabDua = 'দোয়া';
  static const String tabQibla = 'কিবলা';
  static const String tabMore = 'আরও';

  // স্ক্রিনের শিরোনাম
  static const String prayerTitle = 'নামাজের সময়';
  static const String quranTitle = 'কুরআন';
  static const String duaTitle = 'দোয়া';
  static const String qiblaTitle = 'কিবলা';

  // "আরও" তালিকা
  static const String hijri = 'হিজরি ক্যালেন্ডার';
  static const String ramadan = 'রমজান';
  static const String quranSearch = 'কুরআন সার্চ';
  static const String tafsir = 'তাফসির';
  static const String settings = 'সেটিংস';
  static const String about = 'আমাদের সম্পর্কে ও ক্রেডিট';
  static const String hadith = 'হাদিস';
  static const String masala = 'মাসআলা';
  static const String zakat = 'যাকাত';

  static const String notBuiltYet = 'এই অংশটি এখনো তৈরি হয়নি।';

  // নামাজের ওয়াক্ত
  static const String fajr = 'ফজর';
  static const String sunrise = 'সূর্যোদয়';
  static const String dhuhr = 'জোহর';
  static const String asr = 'আসর';
  static const String maghrib = 'মাগরিব';
  static const String isha = 'এশা';

  // নামাজের স্ক্রিন
  static const String nextPrayer = 'পরবর্তী ওয়াক্ত';
  static const String area = 'এলাকা';
  static const String change = 'পরিবর্তন';
  static const String chooseArea = 'এলাকা বাছাই করুন';
  static const String remaining = 'বাকি আছে';
  static const String prayerNote =
      'সময় গণনা করা হয়েছে করাচি পদ্ধতি ও হানাফি আসর ধরে। '
      'ইসলামিক ফাউন্ডেশনের সূচির সাথে মেলানো এখনো বাকি, '
      'তাই এটি চূড়ান্ত নয়।';

  // কুরআন
  static const String sampleBanner =
      'যাচাই বাকি: কুরআনের লেখা ও অনুবাদ এখনো আলেম বা ইমামের পর্যালোচনা পায়নি। '
      '“নমুনা” লেখা দেখলে তা আসল কুরআন নয়।';
  static const String lastRead = 'শেষ পড়া';
  static const String continueReading = 'চালিয়ে যান';
  static const String surah = 'সূরা';
  static const String ayah = 'আয়াত';
  static const String bookmark = 'বুকমার্ক';
  static const String markLastRead = 'এখানে পড়া শেষ';

  // দোয়া
  static const String duaIntro =
      'কুরআনে উল্লেখিত কিছু দোয়া। আয়াতের পাঠ কুরআনের ডেটা থেকে দেখানো হয়।';
  static const String reviewLabel = 'পর্যালোচনা';
  static const String reviewNone = 'পর্যালোচিত নয়';
  static const String reviewDone = 'পর্যালোচিত';
  static const String verseNotDownloaded = 'এই আয়াতের পাঠ এখনো ডাউনলোড হয়নি।';
  static const String partialNote = 'দোয়াটি এই আয়াতের একটি অংশ।';

  // আমাদের সম্পর্কে
  static const String aboutStatus =
      'উন্নয়নাধীন সংস্করণ। কুরআনের লেখা ও অনুবাদ এখনো আলেমের যাচাই পায়নি।';
  static const String creditsTitle = 'ক্রেডিট';
  static const String creditsQuran =
      'আরবি লেখা: Tanzil Project (tanzil.net), উসমানী, অপরিবর্তিত। '
      'বাংলা অনুবাদ: জহুরুল হক, Tanzil-এর সংগ্রহ থেকে (অবাণিজ্যিক ব্যবহারের শর্তে)। '
      'পূর্ণ স্বীকৃতি “উৎস ও স্বীকৃতি” পাতায়।';
  static const String creditsPrayer =
      'নামাজের সময়ের গণনা: adhan_dart লাইব্রেরি (MIT লাইসেন্স)।';
  static const String creditsReviewer =
      'আলেম-পরামর্শদাতা: হাফেজ মাওলানা মোঃ নুরুল আমিন, ঈমাম ও খতিব, '
      'গ্রেটওয়াল সিটি কেন্দ্রীয় জামে মসজিদ। তাঁর পরামর্শ ও পর্যালোচনায় অ্যাপের '
      'দোয়া ও শেখার বিষয় যাচাই করা হচ্ছে। যে লেখায় “যাচাই হয়েছে” চিহ্ন নেই, '
      'তার ওপর তাঁর চূড়ান্ত অনুমোদন আছে বলে ধরা যাবে না।';
  static const String privacyTitle = 'গোপনীয়তা';
  static const String privacyBody =
      'বর্তমান সংস্করণে আপনার বুকমার্ক, শেষ-পড়া ও বেছে নেওয়া এলাকা '
      'শুধু আপনার ফোনে থাকে; কোনো সার্ভারে পাঠানো হয় না। '
      'প্রকাশের আগে পূর্ণ প্রাইভেসি পলিসি যোগ হবে।';
  static const String policyTitle = 'কনটেন্ট-নীতি';
  static const String policyBody =
      'হাদিস, মাসআলা ও যাকাতের বিষয়বস্তু নির্ভরযোগ্য উৎসের অনুমতি এবং '
      'আলেমের পর্যালোচনা ছাড়া যোগ করা হবে না। '
      'কোনো বিষয় পর্যালোচিত না হলে তা স্পষ্ট লেখা থাকবে।';
  static const String licenses = 'ওপেন-সোর্স লাইসেন্স';

  // সেটিংস
  static const String areaSetting = 'এলাকা (নামাজের সময়ের জন্য)';
  static const String textSizeTitle = 'লেখার আকার';
  static const String textSizeNormal = 'স্বাভাবিক';
  static const String textSizeLarge = 'বড়';
  static const String textSizeXLarge = 'আরও বড়';
  static const String textSizeNote =
      'পরিবর্তন সাথে সাথে প্রযোজ্য হয়। ফোনের নিজস্ব লেখার আকারের সাথে এটি গুণ হয়ে কাজ করে।';
}