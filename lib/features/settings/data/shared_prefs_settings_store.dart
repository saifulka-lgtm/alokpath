import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/settings/domain/settings_store.dart';

/// সেটিংস ফোনে স্থায়ীভাবে রাখে। সংরক্ষণ ব্যর্থ হলে অ্যাপ চলতে থাকে।
class SharedPrefsSettingsStore implements SettingsStore {
  // আগের সংস্করণের একই চাবি, যাতে বেছে নেওয়া এলাকা হারায় না।
  static const String _districtKey = 'selected_district_id';
  static const String _textScaleKey = 'text_scale';
  static const String _remindersKey = 'reminder_kinds';
  static const String _hijriAdjustKey = 'hijri_adjust';
  static const String _ramadanStartKey = 'ramadan_start';
  static const String _sehriMarginKey = 'sehri_margin';
  static const String _sehriReminderKey = 'sehri_reminder';
  static const String _iftarReminderKey = 'iftar_reminder';

  Future<T?> _read<T>(T? Function(SharedPreferences prefs) reader) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return reader(prefs);
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(Future<void> Function(SharedPreferences prefs) writer) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await writer(prefs);
    } catch (_) {
      // সংরক্ষণ না হলে পরেরবার ডিফল্ট দেখাবে।
    }
  }

  @override
  Future<String?> readDistrictId() => _read((SharedPreferences p) => p.getString(_districtKey));

  @override
  Future<void> writeDistrictId(String id) =>
      _write((SharedPreferences p) => p.setString(_districtKey, id));

  @override
  Future<double?> readTextScale() => _read((SharedPreferences p) => p.getDouble(_textScaleKey));

  @override
  Future<void> writeTextScale(double value) =>
      _write((SharedPreferences p) => p.setDouble(_textScaleKey, value));

  @override
  Future<Set<String>?> readReminders() async {
    final List<String>? list =
        await _read<List<String>>((SharedPreferences p) => p.getStringList(_remindersKey));
    return list?.toSet();
  }

  @override
  Future<void> writeReminders(Set<String> kinds) =>
      _write((SharedPreferences p) => p.setStringList(_remindersKey, kinds.toList()));

  @override
  Future<int?> readHijriAdjust() => _read((SharedPreferences p) => p.getInt(_hijriAdjustKey));

  @override
  Future<void> writeHijriAdjust(int value) =>
      _write((SharedPreferences p) => p.setInt(_hijriAdjustKey, value));

  @override
  Future<String?> readRamadanStart() =>
      _read((SharedPreferences p) => p.getString(_ramadanStartKey));

  @override
  Future<void> writeRamadanStart(String? isoDate) {
    return _write((SharedPreferences p) async {
      if (isoDate == null) {
        await p.remove(_ramadanStartKey);
      } else {
        await p.setString(_ramadanStartKey, isoDate);
      }
    });
  }

  @override
  Future<int?> readSehriMargin() => _read((SharedPreferences p) => p.getInt(_sehriMarginKey));

  @override
  Future<void> writeSehriMargin(int minutes) =>
      _write((SharedPreferences p) => p.setInt(_sehriMarginKey, minutes));

  @override
  Future<bool?> readSehriReminder() =>
      _read((SharedPreferences p) => p.getBool(_sehriReminderKey));

  @override
  Future<void> writeSehriReminder(bool on) =>
      _write((SharedPreferences p) => p.setBool(_sehriReminderKey, on));

  @override
  Future<bool?> readIftarReminder() =>
      _read((SharedPreferences p) => p.getBool(_iftarReminderKey));

  @override
  Future<void> writeIftarReminder(bool on) =>
      _write((SharedPreferences p) => p.setBool(_iftarReminderKey, on));
}