import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/learn/domain/short_surahs.dart';

/// মুখস্থ-চিহ্ন ফোনে স্থায়ীভাবে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsMemorizedStore implements MemorizedStore {
  static const String _key = 'memorized_surahs';

  Future<Set<int>> _read(SharedPreferences p) async {
    return (p.getStringList(_key) ?? <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  @override
  Future<Set<int>> load() async {
    try {
      return await _read(await SharedPreferences.getInstance());
    } catch (_) {
      return <int>{};
    }
  }

  @override
  Future<bool> toggle(int surahNumber) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final Set<int> items = await _read(p);
      final bool nowOn = !items.remove(surahNumber);
      if (nowOn) items.add(surahNumber);
      await p.setStringList(_key, items.map((int n) => '$n').toList());
      return nowOn;
    } catch (_) {
      return false;
    }
  }
}