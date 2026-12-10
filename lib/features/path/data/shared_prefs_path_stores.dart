import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/path/domain/path_models.dart';

/// অভ্যাস ফোনে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsHabitStore implements HabitStore {
  static const String _habitsKey = 'path_habits';
  static String _doneKey(String dateKey) => 'path_done_$dateKey';

  @override
  Future<List<String>> loadHabits() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return sanitizeHabits(p.getStringList(_habitsKey) ?? <String>[]);
    } catch (_) {
      return <String>[];
    }
  }

  @override
  Future<void> saveHabits(List<String> habits) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setStringList(_habitsKey, sanitizeHabits(habits));
    } catch (_) {}
  }

  @override
  Future<Set<String>> doneOn(String dateKey) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return (p.getStringList(_doneKey(dateKey)) ?? <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  @override
  Future<bool> toggle(String dateKey, String habit) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final Set<String> set =
          (p.getStringList(_doneKey(dateKey)) ?? <String>[]).toSet();
      final bool nowOn = !set.remove(habit);
      if (nowOn) set.add(habit);
      await p.setStringList(_doneKey(dateKey), set.toList()..sort());
      return nowOn;
    } catch (_) {
      return false;
    }
  }
}

/// ভাবনার খাতা ফোনে রাখে। ভুল লেখা চুপচাপ বাদ পড়ে।
class SharedPrefsJournalStore implements JournalStore {
  static const String _key = 'path_journal';

  List<JournalEntry> _read(SharedPreferences p) {
    final List<JournalEntry> out = <JournalEntry>[];
    for (final String s in p.getStringList(_key) ?? <String>[]) {
      try {
        final JournalEntry? e = JournalEntry.fromJson(jsonDecode(s));
        if (e != null) out.add(e);
      } catch (_) {}
    }
    return out;
  }

  Future<void> _write(SharedPreferences p, List<JournalEntry> list) async {
    await p.setStringList(
      _key,
      <String>[for (final JournalEntry e in list) jsonEncode(e.toJson())],
    );
  }

  @override
  Future<List<JournalEntry>> all() async {
    try {
      return _read(await SharedPreferences.getInstance());
    } catch (_) {
      return <JournalEntry>[];
    }
  }

  @override
  Future<void> add(JournalEntry entry) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final List<JournalEntry> list = _read(p)..insert(0, entry);
      if (list.length > maxJournalEntries) {
        list.removeRange(maxJournalEntries, list.length);
      }
      await _write(p, list);
    } catch (_) {}
  }

  @override
  Future<void> remove(String id) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      final List<JournalEntry> list = _read(p)
        ..removeWhere((JournalEntry e) => e.id == id);
      await _write(p, list);
    } catch (_) {}
  }
}