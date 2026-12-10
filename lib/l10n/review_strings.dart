/// ইমাম সাহেবের যাচাই-মতামতের বাংলা লেখা (শুধু প্রিভিউ-APK-তে দেখা যায়)।
class ReviewStrings {
  const ReviewStrings._();

  /// রিপোর্ট পাঠানোর হোয়াটসঅ্যাপ নম্বর, দেশের কোডসহ, "+" ছাড়া। যেমন: 8801XXXXXXXXX
  /// ফাঁকা রাখলে শুধু "কপি করুন" বোতাম আসবে।
  static const String reportPhone = '8801714471709';

  static const String cardTitle = 'আপনার মতামত';
  static const String okLabel = 'ঠিক আছে';
  static const String fixLabel = 'সংশোধন দরকার';
  static const String noteHint = 'কী ভুল বা কী হবে, এখানে লিখুন (ঐচ্ছিক)';

  static const String reportTooltip = 'মতামত পাঠান';
  static const String reportTitle = 'মতামত পাঠান';
  static const String reportHelp =
      'নিচের রিপোর্ট কপি করে হোয়াটসঅ্যাপে পেস্ট করে পাঠিয়ে দিন।';
  static const String copy = 'রিপোর্ট কপি করুন';
  static const String copied = 'রিপোর্ট কপি হয়েছে। এবার হোয়াটসঅ্যাপে পেস্ট করুন।';
  static const String openWhatsapp = 'কপি করে হোয়াটসঅ্যাপ খুলুন';
  static const String whatsappFailed =
      'হোয়াটসঅ্যাপ খোলা যায়নি। রিপোর্ট কপি আছে, নিজে হোয়াটসঅ্যাপ খুলে পেস্ট করুন।';

  // যেকোনো পাতা থেকে মতামত
  static const String fabLabel = 'মতামত';
  static const String sheetTitle = 'এই পাতা নিয়ে মতামত';
  static const String placeHint = 'কোন পাতা বা কী নিয়ে (ঐচ্ছিক)';
  static const String generalHint = 'আপনার মতামত লিখুন';
  static const String save = 'জমা রাখুন';
  static const String saved = 'মতামত জমা হয়েছে।';
  static const String sendAll = 'সব মতামতের রিপোর্ট পাঠান';
  static const String generalHeading = 'পুরো অ্যাপ নিয়ে মতামত:';
}