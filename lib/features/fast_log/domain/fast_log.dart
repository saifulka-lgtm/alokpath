/// কোন কোন দিন রোজা রাখা হয়েছে, তার হিসাব রাখার চুক্তি।
/// দিনের চাবি: "2026-03-05" আকারে।
abstract class FastLogStore {
  Future<Set<String>> load();

  /// চালু করলে true, বন্ধ করলে false ফেরত দেয়।
  Future<bool> toggle(String dateKey);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryFastLogStore implements FastLogStore {
  final Set<String> _days = <String>{};

  @override
  Future<Set<String>> load() async => Set<String>.of(_days);

  @override
  Future<bool> toggle(String dateKey) async {
    if (_days.remove(dateKey)) return false;
    _days.add(dateKey);
    return true;
  }
}