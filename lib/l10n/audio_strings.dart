import 'package:alokpath/core/bn_format.dart';

/// আয়াত শোনার বাংলা লেখা।
class AudioStrings {
  const AudioStrings._();

  static const String playAyah = 'এই আয়াত শুনুন';
  static const String stopAudio = 'থামান';
  static const String playSurah = 'পুরো সূরা শুনুন';
  static const String stopSurah = 'শোনা থামান';
  static const String failed =
      'অডিও চালানো যায়নি। ইন্টারনেট চালু আছে কি না দেখে আবার চেষ্টা করুন।';
  static const String unavailable =
      'এই আয়াতের অডিও এখন পাওয়া যাচ্ছে না। কুরআনের পূর্ণ ফাইল না থাকলে এমন হয়।';
  static const String credit =
      'তিলাওয়াত: মিশারি রাশিদ আল-আফাসি। অডিও আসে আল-কুরআন ক্লাউড '
      '(Islamic Network) থেকে; শোনা আয়াত ফোনে জমা থাকে।';
        static const String playShort = 'শুনুন';
  // বারবার শোনা
  static const String repeatTooltip = 'বারবার শুনুন';
  static const String repeatSurahTooltip = 'পুরো সূরা বারবার শুনুন';
  static String repeatTimes(int n) => '${toBnDigits('$n')} বার শুনুন';

  // সূরা নামানো
  static const String downloadSurah = 'পুরো সূরা ফোনে নামান';
  static const String cancelDownload = 'নামানো বন্ধ করুন';
  static const String downloadedAll = 'এই সূরার অডিও ফোনে আছে';
  static String downloading(int done, int total) =>
      'অডিও নামছে: ${toBnDigits('$done')} / ${toBnDigits('$total')}';
  static String downloadPartial(int failed) =>
      '${toBnDigits('$failed')}টি আয়াতের অডিও নামেনি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  // শুধু ওয়াইফাইতে নামান
  static const String wifiOnlyTitle = 'শুধু ওয়াইফাইতে নামান';
  static const String wifiOnlyNote =
      'চালু থাকলে মোবাইল ডেটায় সূরার অডিও নামবে না, ডেটা বাঁচবে। বন্ধ করলে মোবাইল ডেটাতেও নামবে।';
  static const String wifiOnlyBlocked =
      'ওয়াইফাই পাওয়া যায়নি, তাই অডিও নামেনি। ওয়াইফাই ধরুন, অথবা সেটিংসে "শুধু ওয়াইফাইতে নামান" বন্ধ করুন।';

  // সেটিংসের "অডিও সংরক্ষণ"
  static const String storageTitle = 'অডিও সংরক্ষণ';
  static const String storageNote =
      'শোনা ও নামানো আয়াতের অডিও ফোনে জমা থাকে, ফলে পরে ইন্টারনেট ছাড়াই শোনা যায়। '
      'এগুলো ব্যাকআপে যায় না।';
  static String storageSize(int bytes) =>
      'ফোনে জমা: ${toBnDigits((bytes / 1048576).toStringAsFixed(1))} মেগাবাইট';
  static const String clear = 'জমা অডিও মুছুন';
  static const String clearTitle = 'জমা অডিও মুছবেন?';
  static const String clearBody =
      'শোনা ও নামানো সব অডিও মুছে যাবে। পরে শুনতে আবার ইন্টারনেট লাগবে।';
  static const String no = 'না';
  static const String confirmClear = 'মুছুন';
  static const String cleared = 'জমা অডিও মোছা হয়েছে।';
}