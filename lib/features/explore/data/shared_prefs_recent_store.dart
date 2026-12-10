import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/explore/domain/recent_store.dart';

/// সর্বশেষ দেখা বিষয়ের তালিকা ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsRecentStore implements RecentStore {
  static const String _key = 'explore_recent';

  @override
  Future<List<String>> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final List<String> raw = p.getStringList(_key) ?? <String>[];
      return raw.where((String s) => s.isNotEmpty).take(5).toList();
    } catch (_) {
      return <String>[];
    }
  }

  @override
  Future<void> add(String id) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final List<String> current = p.getStringList(_key) ?? <String>[];
      await p.setStringList(_key, pushRecent(current, id));
    } catch (_) {
      // সংরক্ষণ না হলেও পাতা চলবে।
    }
  }
}