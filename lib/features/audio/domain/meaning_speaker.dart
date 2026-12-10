/// পড়ে শোনানোর ফলাফল।
enum MeaningSpeakResult { started, noVoice, error }

/// ফোনের কণ্ঠে লেখা পড়ে শোনানোর চুক্তি। আসল ও নকল (টেস্টের) দুটোই এটা মানে।
abstract class MeaningSpeaker {
  bool get available;

  /// ফোনে বাংলা কণ্ঠ আছে কি না।
  Future<bool> hasVoice();

  /// স্বাভাবিকভাবে পড়া শেষ হলে একটি সংকেত আসে।
  Stream<void> get finished;

  Future<MeaningSpeakResult> speak(String text);

  Future<void> stop();

  Future<void> dispose();
}

/// পড়ে শোনানোর ব্যবস্থা নেই (ডিফল্ট ও টেস্টের জন্য)।
class NoMeaningSpeaker implements MeaningSpeaker {
  const NoMeaningSpeaker();

  @override
  bool get available => false;

  @override
  Future<bool> hasVoice() async => false;

  @override
  Stream<void> get finished => const Stream<void>.empty();

  @override
  Future<MeaningSpeakResult> speak(String text) async => MeaningSpeakResult.error;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}