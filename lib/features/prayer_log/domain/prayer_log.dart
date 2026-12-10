/// পাঁচ ওয়াক্ত নামাজ।
enum Salah { fajr, dhuhr, asr, maghrib, isha }

/// তারিখের চাবি: 2026-03-05 আকারে।
String dateKey(DateTime d) {
  final String m = d.month.toString().padLeft(2, '0');
  final String day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

/// আজ থেকে পেছনের দিকে [count] দিন (আজ প্রথমে)।
List<DateTime> lastDays(DateTime today, int count) {
  return <DateTime>[
    for (int i = 0; i < count; i++)
      DateTime(today.year, today.month, today.day - i),
  ];
}

/// কোন দিনে কোন ওয়াক্ত পড়া হয়েছে, তার হিসাব রাখার চুক্তি।
abstract class PrayerLogStore {
  Future<Set<Salah>> load(String dateKey);

  /// চালু করলে true, বন্ধ করলে false ফেরত দেয়।
  Future<bool> toggle(String dateKey, Salah salah);

  /// সব দিনের হিসাব (ব্যাকআপের জন্য)। খালি দিন বাদ।
  Future<Map<String, Set<Salah>>> all();
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryPrayerLogStore implements PrayerLogStore {
  final Map<String, Set<Salah>> _days = <String, Set<Salah>>{};

  @override
  Future<Set<Salah>> load(String dateKey) async {
    return Set<Salah>.of(_days[dateKey] ?? <Salah>{});
  }

  @override
  Future<bool> toggle(String dateKey, Salah salah) async {
    final Set<Salah> set = _days.putIfAbsent(dateKey, () => <Salah>{});
    if (set.remove(salah)) return false;
    set.add(salah);
    return true;
  }

  @override
  Future<Map<String, Set<Salah>>> all() async {
    return <String, Set<Salah>>{
      for (final MapEntry<String, Set<Salah>> e in _days.entries)
        if (e.value.isNotEmpty) e.key: Set<Salah>.of(e.value),
    };
  }
}