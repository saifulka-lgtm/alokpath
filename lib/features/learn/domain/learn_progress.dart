/// কুইজের সংরক্ষিত ফল: সর্বোচ্চ স্কোর ও মোট চেষ্টা।
class QuizRecord {
  const QuizRecord({this.bestScore = 0, this.bestTotal = 0, this.attempts = 0});

  final int bestScore;
  final int bestTotal;
  final int attempts;

  bool get hasBest => attempts > 0 && bestTotal > 0;
}

/// কুইজের অগ্রগতি রাখার চুক্তি।
abstract class LearnProgressStore {
  Future<QuizRecord> load();

  /// একটি ফল যোগ করে নতুন অবস্থা ফেরত দেয়।
  Future<QuizRecord> recordResult({required int score, required int total});
}

/// নতুন ফল মিলিয়ে নতুন [QuizRecord] বানায়। অনুপাতে ভালো হলে সর্বোচ্চ বদলায়।
QuizRecord mergeResult(QuizRecord old, int score, int total) {
  if (total <= 0 || score < 0 || score > total) {
    throw ArgumentError('স্কোর ০ থেকে মোট প্রশ্নের মধ্যে হতে হবে');
  }
  final bool better = !old.hasBest || score * old.bestTotal > old.bestScore * total;
  return QuizRecord(
    bestScore: better ? score : old.bestScore,
    bestTotal: better ? total : old.bestTotal,
    attempts: old.attempts + 1,
  );
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্ট); অ্যাপ বন্ধ করলে হারায়।
class MemoryLearnProgressStore implements LearnProgressStore {
  QuizRecord _record = const QuizRecord();

  @override
  Future<QuizRecord> load() async => _record;

  @override
  Future<QuizRecord> recordResult({required int score, required int total}) async {
    _record = mergeResult(_record, score, total);
    return _record;
  }
}