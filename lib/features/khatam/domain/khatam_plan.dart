// কুরআন খতম পরিকল্পনার হিসাব ও সংরক্ষণের চুক্তি।
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';

/// একটি খতম পরিকল্পনা: কবে শুরু, কত দিনে শেষ, এ পর্যন্ত কত পারা পড়া হয়েছে।
class KhatamPlan {
  const KhatamPlan({
    required this.startKey,
    required this.days,
    this.juzDone = 0,
  });

  static const int totalJuz = 30;
  static const List<int> dayOptions = <int>[30, 60, 90, 180, 365];

  /// শুরুর তারিখ "2026-10-31" আকারে।
  final String startKey;
  final int days;
  final int juzDone;

  /// ভুল তথ্য হলে null ফেরত দেয়।
  static KhatamPlan? safe(String startKey, int days, int juzDone) {
    final DateTime? d = DateTime.tryParse(startKey);
    if (d == null || dateKey(d) != startKey) return null;
    if (!dayOptions.contains(days)) return null;
    int done = juzDone;
    if (done < 0) done = 0;
    if (done > totalJuz) done = totalJuz;
    return KhatamPlan(startKey: startKey, days: days, juzDone: done);
  }

  KhatamPlan withDone(int value) {
    int done = value;
    if (done < 0) done = 0;
    if (done > totalJuz) done = totalJuz;
    return KhatamPlan(startKey: startKey, days: days, juzDone: done);
  }

  bool get finished => juzDone >= totalJuz;

  int _rawDay(DateTime now) {
    final DateTime s = DateTime.parse(startKey);
    final int diff = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(s.year, s.month, s.day))
        .inDays;
    return diff + 1;
  }

  /// আজ পরিকল্পনার কত নম্বর দিন (১ থেকে days-এর মধ্যে)।
  int dayNumber(DateTime now) {
    int n = _rawDay(now);
    if (n < 1) n = 1;
    if (n > days) n = days;
    return n;
  }

  /// নির্ধারিত দিন পার হয়ে গেছে কি না।
  bool isPastEnd(DateTime now) => _rawDay(now) > days;

  /// আজ শেষে মোট কত পারা পড়া হওয়ার কথা।
  int targetByToday(DateTime now) => (totalJuz * dayNumber(now)) ~/ days;
}

/// খতম পরিকল্পনা ফোনে রাখার চুক্তি।
abstract class KhatamStore {
  Future<KhatamPlan?> load();
  Future<void> save(KhatamPlan plan);
  Future<void> clear();
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryKhatamStore implements KhatamStore {
  KhatamPlan? _plan;

  @override
  Future<KhatamPlan?> load() async => _plan;

  @override
  Future<void> save(KhatamPlan plan) async => _plan = plan;

  @override
  Future<void> clear() async => _plan = null;
}