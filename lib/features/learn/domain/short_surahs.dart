import 'package:alokpath/features/quran/domain/quran_models.dart';

/// "ছোট সূরা শিখুন"-এ দেখানো সূরার নম্বর, নূরানী পদ্ধতির বইয়ের ক্রমে।
/// ক্রম ও তালিকা ইমাম সাহেবের যাচাই বাকি।
const List<int> kShortSurahNumbers = <int>[
  1, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114,
];

/// [all] থেকে ছোট সূরাগুলো তালিকার ক্রমে বেছে দেয়। যেটা [all]-এ নেই তা বাদ যায়।
List<Chapter> pickShortSurahs(List<Chapter> all) {
  return <Chapter>[
    for (final int n in kShortSurahNumbers)
      ...all.where((Chapter c) => c.number == n),
  ];
}

/// মুখস্থ-চিহ্ন রাখার চুক্তি (ব্যবহারকারীর নিজের হিসাব)।
abstract class MemorizedStore {
  Future<Set<int>> load();

  /// চিহ্ন উল্টে দেয়। এখন চিহ্নিত থাকলে true ফেরত দেয়।
  Future<bool> toggle(int surahNumber);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্ট); অ্যাপ বন্ধ করলে হারায়।
class MemoryMemorizedStore implements MemorizedStore {
  final Set<int> _items = <int>{};

  @override
  Future<Set<int>> load() async => Set<int>.of(_items);

  @override
  Future<bool> toggle(int surahNumber) async {
    if (_items.remove(surahNumber)) return false;
    _items.add(surahNumber);
    return true;
  }
}