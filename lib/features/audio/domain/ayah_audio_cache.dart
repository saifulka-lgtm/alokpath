// ignore_for_file: prefer_initializing_formals

/// ফোনে জমা আয়াতের অডিওর চুক্তি। আসল ফাইল-জমা ও টেস্টের স্মৃতি-জমা দুটোই এটা মানে।
abstract class AyahAudioCache {
  /// ফোনে থাকলে ফাইলের পথ, নইলে null।
  Future<String?> localPath(int number);

  /// ঠিকানা থেকে এনে জমা রাখে। আগে থেকে থাকলে কিছু না করে true দেয়; না পারলে false।
  Future<bool> ensure(int number, String url);

  /// জমা অডিওর মোট আকার (বাইট)।
  Future<int> sizeBytes();

  /// সব জমা অডিও মোছে।
  Future<void> clear();
}

/// শুধু মেমরিতে রাখা জমা (ডিফল্ট ও টেস্টের জন্য)। [fetcher] না থাকলে কিছু আনে না।
class MemoryAyahAudioCache implements AyahAudioCache {
  MemoryAyahAudioCache({Future<bool> Function(int number, String url)? fetcher})
      : _fetcher = fetcher;

  final Future<bool> Function(int number, String url)? _fetcher;
  final Set<int> _have = <int>{};

  /// টেস্টে দেখার জন্য: কোন কোন নম্বর আনার চেষ্টা হয়েছে।
  final List<int> fetched = <int>[];

  /// টেস্টে আগে থেকে জমা বসানোর জন্য।
  void preload(int number) => _have.add(number);

  @override
  Future<String?> localPath(int number) async =>
      _have.contains(number) ? 'memory:$number' : null;

  @override
  Future<bool> ensure(int number, String url) async {
    if (_have.contains(number)) return true;
    final Future<bool> Function(int, String)? fetcher = _fetcher;
    if (fetcher == null) return false;
    fetched.add(number);
    final bool ok = await fetcher(number, url);
    if (ok) _have.add(number);
    return ok;
  }

  @override
  Future<int> sizeBytes() async => _have.length * 100000;

  @override
  Future<void> clear() async => _have.clear();
}