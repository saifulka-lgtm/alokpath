import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/settings/domain/theme_mode_controller.dart';

/// থিমের পছন্দ ফোনে রাখে।
class SharedPrefsThemeModeStore implements ThemeModeStore {
  static const String _key = 'theme_mode';

  @override
  Future<String?> read() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    return p.getString(_key);
  }

  @override
  Future<void> write(String value) async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setString(_key, value);
  }
}