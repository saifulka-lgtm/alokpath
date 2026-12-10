import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/learn/domain/lesson_progress.dart';

/// সম্পন্ন পাঠ ফোনে স্থায়ীভাবে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsLessonProgressStore implements LessonProgressStore {
  static const String _key = 'completed_lessons';

  @override
  Future<Set<String>> loadCompleted() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return (p.getStringList(_key) ?? <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  @override
  Future<void> markCompleted(String lessonId) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final Set<String> done = (p.getStringList(_key) ?? <String>[]).toSet()
        ..add(lessonId);
      await p.setStringList(_key, done.toList());
    } catch (_) {
      // সংরক্ষণ না হলে পরেরবার পাঠটি আবার অসম্পন্ন দেখাবে।
    }
  }
}