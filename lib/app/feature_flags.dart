/// কোন ফিচার চালু বা বন্ধ, তার সুইচ।
/// হাদিস, মাসআলা, যাকাত, "ইসলাম শিখুন" ও "দৈনন্দিন দোয়া" বন্ধ থাকবে যতক্ষণ না
/// উৎসের অনুমতি ও আলেমের পর্যালোচনা পাওয়া যায়। তখন শুধু false -> true করলেই চালু হবে।
class FeatureFlags {
  FeatureFlags._();

  static final bool hadith = false;
  static final bool masala = false;
  static final bool zakat = false;
  static final bool learning = false;
  /// চালু (২০২৬-১২-০৪): ২৩১টি দোয়া ইমাম সাহেবের যাচাই পেয়েছে, ব্যবহারকারীর সম্মতিতে।
  /// অযাচাই এন্ট্রি (যেমন hm-232) এখনো লুকানো থাকে; শুধু reviewed এন্ট্রি দেখায়।
  static final bool adhkar = true;

  /// শুধু ডেভেলপারের নিজের ফোনে অপর্যালোচিত লেখা দেখে যাচাই করার প্রিভিউ।
  /// চালু হয় কেবল: flutter run --dart-define=ALOKPATH_PREVIEW=true
  /// সাধারণ ও release বিল্ডে এটা সবসময় false।
  static const bool reviewPreview = bool.fromEnvironment('ALOKPATH_PREVIEW');
}