import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/khatam/domain/khatam_plan.dart';

/// খতম পরিকল্পনা ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsKhatamStore implements KhatamStore {
  static const String _key = 'khatam_plan';

  @override
  Future<KhatamPlan?> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final String? raw = p.getString(_key);
      if (raw == null) return null;
      final List<String> parts = raw.split('|');
      if (parts.length != 3) return null;
      final int? days = int.tryParse(parts[1]);
      final int? done = int.tryParse(parts[2]);
      if (days == null || done == null) return null;
      return KhatamPlan.safe(parts[0], days, done);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(KhatamPlan plan) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setString(
        _key,
        '${plan.startKey}|${plan.days}|${plan.juzDone}',
      );
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (_) {}
  }
}