/// ফোন এখন ওয়াইফাই (বা তারের নেট) ধরে আছে কি না জানায়। মোবাইল ডেটা হলে false।
abstract class NetworkGate {
  Future<bool> isUnmetered();
}

/// "শুধু ওয়াইফাইতে নামান" সুইচের পছন্দ ফোনে রাখে। ব্যাকআপে যায় না।
abstract class WifiOnlyStore {
  Future<bool> load();
  Future<void> save(bool wifiOnly);
}

/// টেস্ট ও ডিফল্টের জন্য মেমরির পছন্দ। শুরুতে চালু (ডেটা বাঁচাতে)।
class MemoryWifiOnlyStore implements WifiOnlyStore {
  MemoryWifiOnlyStore({bool initial = true}) : _value = initial;

  bool _value;

  @override
  Future<bool> load() async => _value;

  @override
  Future<void> save(bool wifiOnly) async => _value = wifiOnly;
}
