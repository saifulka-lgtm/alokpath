/// কম্পাস সেন্সরের একটি পাঠ।
class CompassSample {
  const CompassSample({
    required this.heading,
    required this.accuracyDegrees,
    required this.needsCalibration,
  });

  /// ফোনের সামনের দিক, উত্তর থেকে ঘড়ির কাঁটার দিকে ডিগ্রি (০ থেকে ৩৬০-এর কম)।
  final double heading;

  /// আনুমানিক ভুলের পরিমাণ (±ডিগ্রি); -১ মানে জানা নেই।
  final double accuracyDegrees;

  /// ফোনকে ৮-এর মতো ঘুরানো উচিত কি না।
  final bool needsCalibration;
}

/// কম্পাসের উৎসের চুক্তি। আসল সেন্সর আলাদা ফাইলে; টেস্টে নকল বসে।
abstract class CompassFeed {
  /// এই ফোনে কম্পাসের দিক জানার উপায় আছে কি না।
  Future<bool> isAvailable();

  /// শুনতে শুরু করলে সেন্সর চালু হয়, শোনা বন্ধ করলে বন্ধ হয়।
  Stream<CompassSample> samples();
}

/// কম্পাস নেই। টেস্টে এবং ডিফল্ট হিসেবে ব্যবহার হয়।
class NoCompassFeed implements CompassFeed {
  const NoCompassFeed();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Stream<CompassSample> samples() => const Stream<CompassSample>.empty();
}