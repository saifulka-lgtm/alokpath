/// তাসবিহ গণকের অবস্থা: এখন পর্যন্ত গোনা সংখ্যা ও লক্ষ্য (০ মানে লক্ষ্য নেই)।
class TasbihState {
  const TasbihState({this.count = 0, this.target = 33});

  /// ফোনে সংরক্ষিত ভুল মান এলে নিরাপদ মানে ফিরিয়ে আনে।
  factory TasbihState.safe({required int count, required int target}) {
    final int c = count < 0 ? 0 : (count > maxCount ? maxCount : count);
    final int t = targetOptions.contains(target) ? target : 33;
    return TasbihState(count: c, target: t);
  }

  static const List<int> targetOptions = <int>[33, 99, 100, 0];
  static const int maxCount = 999999;

  final int count;
  final int target;

  bool get hasTarget => target > 0;
  bool get completed => hasTarget && count >= target;
  double get progress {
    if (!hasTarget) return 0;
    return count >= target ? 1.0 : count / target;
  }

  TasbihState tapped() {
    if (count >= maxCount) return this;
    return TasbihState(count: count + 1, target: target);
  }

  TasbihState reset() => TasbihState(target: target);

  TasbihState withTarget(int value) {
    return TasbihState.safe(count: count, target: value);
  }
}

/// তাসবিহের অবস্থা রাখার চুক্তি।
abstract class TasbihStore {
  Future<TasbihState> load();
  Future<void> save(TasbihState state);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryTasbihStore implements TasbihStore {
  MemoryTasbihStore([TasbihState initial = const TasbihState()])
      : _state = initial;

  TasbihState _state;

  @override
  Future<TasbihState> load() async => _state;

  @override
  Future<void> save(TasbihState state) async {
    _state = state;
  }
}