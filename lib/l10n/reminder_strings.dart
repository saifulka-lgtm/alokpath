/// নামাজের রিমাইন্ডারের বাংলা লেখা।
class ReminderStrings {
  const ReminderStrings._();

  static const String title = 'নামাজের রিমাইন্ডার';
  static const String note =
      'চালু করলে ওয়াক্ত হলে ফোনে নোটিফিকেশন আসবে। প্রতিবার অ্যাপ খুললে পরের ৭ দিনের '
      'রিমাইন্ডার সাজানো হয়, তাই অন্তত সপ্তাহে একবার অ্যাপ খুলুন। নামাজের সময় এখনও '
      'অফিসিয়াল সময়সূচির সাথে মেলানো হয়নি।';

  static const String permissionTitle = 'নোটিফিকেশনের অনুমতি';
  static const String permissionBody =
      'ওয়াক্ত হলে আপনাকে জানাতে অ্যাপের নোটিফিকেশন পাঠানোর অনুমতি দরকার। '
      'ঠিক সময়ে বাজাতে ফোন "অ্যালার্ম ও রিমাইন্ডার" অনুমতিও চাইতে পারে।';
  static const String allow = 'অনুমতি দিন';
  static const String notNow = 'এখন না';
  static const String permissionDenied =
      'অনুমতি পাওয়া যায়নি। ফোনের সেটিংস থেকে অ্যাপের নোটিফিকেশন চালু করুন।';

  static const String channelName = 'নামাজের ওয়াক্ত';
  static const String channelDescription = 'নামাজের ওয়াক্তের রিমাইন্ডার';

  /// নোটিফিকেশনের লেখা। যেমন: "নামাজের ওয়াক্ত হয়েছে • ঢাকা, ০৪:৪৮ এএম"
  static String body(String area, String clock) {
    return 'নামাজের ওয়াক্ত হয়েছে • $area, $clock';
  }
}