/// অডিও প্লেয়ার থেকে আসা ঘটনা।
enum AyahPlayerEvent { loading, playing, completed }

/// আয়াত বাজানোর চুক্তি। আসল প্লেয়ার ও টেস্টের নকল প্লেয়ার দুটোই এটা মানে।
abstract class AyahPlayer {
  /// প্লেয়ার আছে কি না (না থাকলে অ্যাপে শোনার বোতাম দেখানো হয় না)।
  bool get available;

  Stream<AyahPlayerEvent> get events;

  /// ঠিকানার অডিও বাজানো শুরু করে। না পারলে ত্রুটি ছোঁড়ে।
  Future<void> play(String url);

  Future<void> stop();

  Future<void> dispose();
}

/// প্লেয়ার ছাড়া অবস্থা (ডিফল্ট ও টেস্টে)।
class NoAyahPlayer implements AyahPlayer {
  const NoAyahPlayer();

  @override
  bool get available => false;

  @override
  Stream<AyahPlayerEvent> get events => const Stream<AyahPlayerEvent>.empty();

  @override
  Future<void> play(String url) async => throw StateError('প্লেয়ার নেই');

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}