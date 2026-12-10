import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/learn/domain/learn_progress.dart';

/// কুইজের অগ্রগতি ফোনে স্থায়ীভাবে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsLearnProgressStore implements LearnProgressStore {
  static const String _bestScoreKey = 'quiz_best_score';
  static const String _bestTotalKey = 'quiz_best_total';
  static const String _attemptsKey = 'quiz_attempts';

  @override
  Future<QuizRecord> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return QuizRecord(
        bestScore: p.getInt(_bestScoreKey) ?? 0,
        bestTotal: p.getInt(_bestTotalKey) ?? 0,
        attempts: p.getInt(_attemptsKey) ?? 0,
      );
    } catch (_) {
      return const QuizRecord();
    }
  }

  @override
  Future<QuizRecord> recordResult({required int score, required int total}) async {
    final QuizRecord merged = mergeResult(await load(), score, total);
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setInt(_bestScoreKey, merged.bestScore);
      await p.setInt(_bestTotalKey, merged.bestTotal);
      await p.setInt(_attemptsKey, merged.attempts);
    } catch (_) {
      // সংরক্ষণ না হলে এবারের ফল শুধু এই সেশনে দেখাবে।
    }
    return merged;
  }
}