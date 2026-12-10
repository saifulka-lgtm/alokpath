import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/fast_log/domain/fast_log.dart';

/// রোজার দিনগুলো ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsFastLogStore implements FastLogStore {
  static const String _key = 'fast_days';
  static final RegExp _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Set<String> _read(SharedPreferences p) {
    return (p.getStringList(_key) ?? <String>[])
        .where((String s) => _date.hasMatch(s))
        .toSet();
  }

  @override
  Future<Set<String>> load() async {
    try {
      return _read(await SharedPreferences.getInstance());
    } catch (_) {
      return <String>{};
    }
  }

  @override
  Future<bool> toggle(String dateKey) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final Set<String> days = _read(p);
      final bool nowOn = !days.remove(dateKey);
      if (nowOn) days.add(dateKey);
      final List<String> sorted = days.toList()..sort();
      await p.setStringList(_key, sorted);
      return nowOn;
    } catch (_) {
      return false;
    }
  }
}