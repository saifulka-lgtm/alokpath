import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/explore/domain/quiz_store.dart';

/// কুইজের সেরা স্কোর ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsQuizStore implements QuizStore {
  static const String _key = 'quiz_best';

  @override
  Future<int> best() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final int v = p.getInt(_key) ?? 0;
      return v < 0 ? 0 : v;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<void> saveBest(int score) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final int current = p.getInt(_key) ?? 0;
      if (score > current) await p.setInt(_key, score);
    } catch (_) {
      // সংরক্ষণ না হলেও কুইজ চলবে।
    }
  }
}