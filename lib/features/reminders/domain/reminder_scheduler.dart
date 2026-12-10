/// ফোনকে যা দেখাতে বলা হবে। bdTime = বাংলাদেশের ঘড়ির সময় (UTC-চিহ্নিত DateTime)।
class ReminderMessage {
  const ReminderMessage({
    required this.id,
    required this.bdTime,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime bdTime;
  final String title;
  final String body;
}

/// রিমাইন্ডার সাজানোর চুক্তি। আসল ফোন-সংস্করণ আলাদা ফাইলে; টেস্টে নকল বসে।
abstract class ReminderScheduler {
  Future<void> init();

  /// ব্যবহারকারীর কাছে অনুমতি চায়। পেলে true।
  Future<bool> requestPermission();

  /// আগের সব সাজানো রিমাইন্ডার মুছে নতুন তালিকা সাজায়।
  Future<void> replaceAll(List<ReminderMessage> messages);

  Future<void> cancelAll();
}

/// কিছু করে না। টেস্টে এবং ডিফল্ট হিসেবে ব্যবহার হয়।
class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> replaceAll(List<ReminderMessage> messages) async {}

  @override
  Future<void> cancelAll() async {}
}