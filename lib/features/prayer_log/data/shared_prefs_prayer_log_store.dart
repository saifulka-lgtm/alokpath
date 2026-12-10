import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';

/// নামাজের হিসাব ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsPrayerLogStore implements PrayerLogStore {
  static const String _prefix = 'prayer_log_';

  static String _key(String dateKey) => '$_prefix$dateKey';

  Set<Salah> _decode(List<String>? raw) {
    return (raw ?? <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .where((int i) => i >= 0 && i < Salah.values.length)
        .map((int i) => Salah.values[i])
        .toSet();
  }

  @override
  Future<Set<Salah>> load(String dateKey) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return _decode(p.getStringList(_key(dateKey)));
    } catch (_) {
      return <Salah>{};
    }
  }

  @override
  Future<bool> toggle(String dateKey, Salah salah) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final Set<Salah> set = _decode(p.getStringList(_key(dateKey)));
      final bool nowOn = !set.remove(salah);
      if (nowOn) set.add(salah);
      final List<int> indexes = set.map((Salah s) => s.index).toList()..sort();
      await p.setStringList(
        _key(dateKey),
        indexes.map((int i) => '$i').toList(),
      );
      return nowOn;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, Set<Salah>>> all() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final Map<String, Set<Salah>> out = <String, Set<Salah>>{};
      for (final String k in p.getKeys()) {
        if (!k.startsWith(_prefix)) continue;
        final Set<Salah> set = _decode(p.getStringList(k));
        if (set.isNotEmpty) out[k.substring(_prefix.length)] = set;
      }
      return out;
    } catch (_) {
      return <String, Set<Salah>>{};
    }
  }
}