/// সর্বশেষ দেখা বিষয় বা নবীর আইডির তালিকা (নতুনটি আগে)।
abstract class RecentStore {
  Future<List<String>> load();
  Future<void> add(String id);
}

/// [id]-কে সামনে এনে তালিকা বানায়; আগে থাকলে সরিয়ে দেয়; সর্বোচ্চ [max]টি রাখে।
List<String> pushRecent(List<String> current, String id, {int max = 5}) {
  final List<String> out = <String>[
    id,
    ...current.where((String s) => s != id),
  ];
  return out.length > max ? out.sublist(0, max) : out;
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryRecentStore implements RecentStore {
  List<String> _items = <String>[];

  @override
  Future<List<String>> load() async => List<String>.of(_items);

  @override
  Future<void> add(String id) async {
    _items = pushRecent(_items, id);
  }
}