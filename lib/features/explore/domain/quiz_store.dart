/// কুইজের সেরা স্কোর রাখার চুক্তি।
abstract class QuizStore {
  /// এ পর্যন্ত সেরা স্কোর; না থাকলে ০।
  Future<int> best();

  /// [score] আগের সেরার চেয়ে বেশি হলেই রাখে; নইলে কিছু বদলায় না।
  Future<void> saveBest(int score);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryQuizStore implements QuizStore {
  int _best = 0;

  @override
  Future<int> best() async => _best;

  @override
  Future<void> saveBest(int score) async {
    if (score > _best) _best = score;
  }
}