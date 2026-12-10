/// যাকাত ক্যালকুলেটরের বাংলা লেখা।
class ZakatStrings {
  const ZakatStrings._();

  static const String title = 'যাকাত ক্যালকুলেটর';

  static const String reviewBanner =
      'যাচাই বাকি: নেসাবের পরিমাণ ও হার এখনো কোনো আলেম বা ইমামের পর্যালোচনা '
      'পায়নি। এটি শুধু আনুমানিক হিসাব; যাকাত দেওয়ার আগে একজন আলেমের সাথে '
      'মিলিয়ে নিন।';

  static const String basisTitle = 'নেসাব কিসের হিসাবে';
  static const String basisSilver = 'রূপা';
  static const String basisGold = 'সোনা';

  static const String assetsTitle = 'আপনার সম্পদ';
  static const String pricesTitle = 'আজকের দাম (প্রতি গ্রাম)';
  static const String debtsTitle = 'দেনা';

  static const String cash = 'নগদ টাকা ও ব্যাংকে জমা (টাকা)';
  static const String goldGrams = 'সোনা (গ্রাম)';
  static const String silverGrams = 'রূপা (গ্রাম)';
  static const String businessGoods = 'ব্যবসার মালামাল (বাজারদর, টাকা)';
  static const String receivables = 'পাওনা, যা পাওয়ার আশা আছে (টাকা)';
  static const String goldPrice = 'সোনার দাম (টাকা/গ্রাম)';
  static const String silverPrice = 'রূপার দাম (টাকা/গ্রাম)';
  static const String debts = 'এখনই শোধ করতে হবে এমন দেনা (টাকা)';

  static const String calculate = 'হিসাব করুন';
  static const String badNumber =
      'সংখ্যা ঠিকমতো লিখুন। শুধু অঙ্ক, কমা ও একটি দশমিক বিন্দু চলবে।';

  static const String resultTitle = 'ফলাফল';
  static const String totalAssets = 'মোট সম্পদ';
  static const String debtsShown = 'দেনা';
  static const String netWealth = 'নিট সম্পদ';
  static const String nisabValue = 'নেসাবের মূল্য';
  static const String zakatDue = 'যাকাত';

  static const String missingPrice =
      'নেসাব ও সোনা-রূপার মূল্য বের করতে দাম লাগে। যে ধাতুর হিসাবে নেসাব ধরেছেন '
      'এবং যে ধাতু আছে, তাদের প্রতি গ্রামের দাম লিখুন।';
  static const String notDue =
      'আপনার নিট সম্পদ নেসাবের মূল্যের চেয়ে কম। এই হিসাবে যাকাত আসছে না।';
  static const String due = 'আপনার নিট সম্পদ নেসাব পর্যন্ত পৌঁছেছে।';

  static const String hawlNote =
      'মনে রাখবেন: নেসাব পূর্ণ হওয়ার পর এক বছর পার হলে তবেই যাকাত ফরয। এই '
      'ক্যালকুলেটর বছর পূর্ণ হওয়ার শর্ত দেখে না।';
  static const String privacyNote =
      'আপনার লেখা সংখ্যা ফোনেই থাকে; কোথাও পাঠানো বা সংরক্ষণ করা হয় না।';
}