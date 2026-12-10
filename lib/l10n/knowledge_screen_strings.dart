/// মাসআলা ও হাদিসের স্ক্রিনের বাংলা লেখা।
class KnowledgeScreenStrings {
  const KnowledgeScreenStrings._();

  static const String intro =
      'প্রতিটি লেখার সাথে উৎস এবং পর্যালোচকের নাম ও তারিখ দেখানো হয়।';
  static const String emptyTitle = 'এখনো কোনো লেখা নেই';
  static const String emptyBody =
      'আলেমের পর্যালোচনা ও উৎসের অনুমতি পাওয়ার পর লেখা যোগ হবে।';
  static const String sourcesHeading = 'উৎস';
  static const String adhkarTitle = 'দৈনন্দিন দোয়া';
  static const String previewBadge =
      'যাচাই বাকি — শুধু প্রিভিউ, প্রকাশের জন্য নয়';
  static const String ayahAudioNote =
      'অডিওতে এই আয়াত/সূরার পুরোটা বাজে। বইয়ে হয়তো এর অংশ উল্লেখ আছে।';

  static String reviewedBy(String name, String date) =>
      'পর্যালোচক: $name · তারিখ: $date';
}