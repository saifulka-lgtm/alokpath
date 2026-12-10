/// কুরআন সার্চের বাংলা লেখা।
class SearchStrings {
  const SearchStrings._();

  static const String hint = 'আরবি, বাংলা অনুবাদ বা সূরার নাম লিখুন';
  static const String help =
      'আরবি বা বাংলা শব্দ, সূরার নাম, অথবা "২:২৫৫"-এর মতো আয়াত-নম্বর লিখে খুঁজুন। '
      'একাধিক শব্দ লিখলে সবগুলো আছে এমন আয়াত দেখানো হবে।';
  static const String noResult = 'কিছু পাওয়া যায়নি।';

  static const String approximate =
      'হুবহু মিল পাওয়া যায়নি। কাছাকাছি শব্দের ফল দেখানো হচ্ছে।';

  static String resultCount(String n) => 'মোট $nটি ফল';
  static String truncated(String n) =>
      'প্রথম $nটি দেখানো হচ্ছে। আরও নির্দিষ্ট করে লিখলে ফল কমবে।';
}