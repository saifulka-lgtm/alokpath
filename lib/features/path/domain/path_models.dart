// "আমার পথ": অভ্যাস ও ভাবনার খাতার মডেল এবং সংরক্ষণের চুক্তি।

/// সর্বোচ্চ কয়টি অভ্যাস বেছে নেওয়া যায়।
const int maxHabits = 3;

/// একটি অভ্যাসের নামের সর্বোচ্চ দৈর্ঘ্য।
const int maxHabitLen = 40;

/// ভাবনার খাতায় সর্বোচ্চ কয়টি লেখা রাখা হয়।
const int maxJournalEntries = 500;

final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// অভ্যাসের তালিকা পরিষ্কার করে: ফাঁকা বাদ, দৈর্ঘ্য কাটা, একই নাম একবার, সর্বোচ্চ ৩টি।
List<String> sanitizeHabits(Iterable<String> raw) {
  final List<String> out = <String>[];
  for (final String h in raw) {
    String t = h.trim();
    if (t.isEmpty) continue;
    if (t.length > maxHabitLen) t = t.substring(0, maxHabitLen);
    if (out.contains(t)) continue;
    out.add(t);
    if (out.length >= maxHabits) break;
  }
  return out;
}

/// ২০২৪-০১-০১ থেকে কত সপ্তাহ পার হয়েছে (সাপ্তাহিক প্রশ্ন বাছাইয়ের জন্য)।
int weekIndex(DateTime now) {
  final int days = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(2024, 1, 1))
      .inDays;
  return days < 0 ? 0 : days ~/ 7;
}

/// ভাবনার খাতার একটি লেখা।
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.dateKey,
    required this.text,
  });

  static const int maxLen = 600;

  final String id;

  /// "2026-10-31" আকারে।
  final String dateKey;
  final String text;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'dateKey': dateKey,
        'text': text,
      };

  /// ভুল হলে null ফেরত দেয়।
  static JournalEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? d = raw['dateKey'];
    final Object? t = raw['text'];
    if (id is! String || id.isEmpty) return null;
    if (d is! String || !_datePattern.hasMatch(d)) return null;
    if (t is! String || t.trim().isEmpty) return null;
    final String text = t.length > maxLen ? t.substring(0, maxLen) : t;
    return JournalEntry(id: id, dateKey: d, text: text);
  }
}

/// অভ্যাস ও কোন দিন কোনটি করা হয়েছে, তার চুক্তি।
abstract class HabitStore {
  Future<List<String>> loadHabits();
  Future<void> saveHabits(List<String> habits);

  /// ওই দিনে যে অভ্যাসগুলো করা হয়েছে।
  Future<Set<String>> doneOn(String dateKey);

  /// চালু করলে true, বন্ধ করলে false ফেরত দেয়।
  Future<bool> toggle(String dateKey, String habit);
}

/// ভাবনার খাতা সংরক্ষণের চুক্তি। নতুন লেখা আগে।
abstract class JournalStore {
  Future<List<JournalEntry>> all();
  Future<void> add(JournalEntry entry);
  Future<void> remove(String id);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryHabitStore implements HabitStore {
  List<String> _habits = <String>[];
  final Map<String, Set<String>> _done = <String, Set<String>>{};

  @override
  Future<List<String>> loadHabits() async => List<String>.of(_habits);

  @override
  Future<void> saveHabits(List<String> habits) async {
    _habits = sanitizeHabits(habits);
  }

  @override
  Future<Set<String>> doneOn(String dateKey) async {
    return Set<String>.of(_done[dateKey] ?? <String>{});
  }

  @override
  Future<bool> toggle(String dateKey, String habit) async {
    final Set<String> set = _done.putIfAbsent(dateKey, () => <String>{});
    if (set.remove(habit)) return false;
    set.add(habit);
    return true;
  }
}

class MemoryJournalStore implements JournalStore {
  final List<JournalEntry> _entries = <JournalEntry>[];

  @override
  Future<List<JournalEntry>> all() async => List<JournalEntry>.of(_entries);

  @override
  Future<void> add(JournalEntry entry) async {
    _entries.insert(0, entry);
    if (_entries.length > maxJournalEntries) {
      _entries.removeRange(maxJournalEntries, _entries.length);
    }
  }

  @override
  Future<void> remove(String id) async {
    _entries.removeWhere((JournalEntry e) => e.id == id);
  }
}