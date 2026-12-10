import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';

/// তাসবিহের সংখ্যা ও লক্ষ্য ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsTasbihStore implements TasbihStore {
  static const String _countKey = 'tasbih_count';
  static const String _targetKey = 'tasbih_target';

  @override
  Future<TasbihState> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return TasbihState.safe(
        count: p.getInt(_countKey) ?? 0,
        target: p.getInt(_targetKey) ?? 33,
      );
    } catch (_) {
      return const TasbihState();
    }
  }

  @override
  Future<void> save(TasbihState state) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setInt(_countKey, state.count);
      await p.setInt(_targetKey, state.target);
    } catch (_) {
      // সংরক্ষণ না হলেও গণক চলবে।
    }
  }
}