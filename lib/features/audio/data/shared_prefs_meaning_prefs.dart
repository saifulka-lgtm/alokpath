import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/audio/domain/meaning_controller.dart';

/// "অর্থ শুনুন" সুইচের পছন্দ ফোনে রাখে। ব্যাকআপে যায় না।
class SharedPrefsMeaningPrefsStore implements MeaningPrefsStore {
  static const String _key = 'meaning_enabled';

  @override
  Future<bool> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return p.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> save(bool enabled) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setBool(_key, enabled);
    } catch (_) {
      // সংরক্ষণ না হলে পরেরবার বন্ধ অবস্থায় শুরু হবে।
    }
  }
}