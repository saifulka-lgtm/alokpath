/// সম্পন্ন পাঠগুলোর তালিকা রাখার চুক্তি।
abstract class LessonProgressStore {
  Future<Set<String>> loadCompleted();
  Future<void> markCompleted(String lessonId);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্ট); অ্যাপ বন্ধ করলে হারায়।
class MemoryLessonProgressStore implements LessonProgressStore {
  final Set<String> _done = <String>{};

  @override
  Future<Set<String>> loadCompleted() async => Set<String>.of(_done);

  @override
  Future<void> markCompleted(String lessonId) async {
    _done.add(lessonId);
  }
}