import 'package:flutter/foundation.dart';

import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/reminders/domain/reminder_plan.dart';
import 'package:alokpath/features/settings/domain/settings_store.dart';

/// বর্তমান সেটিংস ধরে রাখে। বদলালে যারা শুনছে তাদের জানায়।
class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final SettingsStore _store;

  /// গ্রহণযোগ্য লেখার আকার: স্বাভাবিক, বড়, আরও বড়।
  static const List<double> textScaleOptions = <double>[1.0, 1.15, 1.3];

  /// হিজরি তারিখ সমন্বয়: এক দিন কম, স্বাভাবিক, এক দিন বেশি।
  static const List<int> hijriAdjustOptions = <int>[-1, 0, 1];

  /// বাংলাদেশের চাঁদ দেখার সাথে একটি যাচাই-করা উদাহরণ মেলাতে ডিফল্ট -১।
  static const int defaultHijriAdjust = -1;

  /// সেহরির শেষ সময় ফজরের কত মিনিট আগে (অযাচাইকৃত; ডিফল্ট ০)।
  static const List<int> sehriMarginOptions = <int>[0, 3, 5, 10];
  static const int defaultSehriMargin = 0;

  District _district = kDistricts.first;
  double _textScale = 1.0;
  Set<PrayerKind> _reminders = <PrayerKind>{};
  int _hijriAdjust = defaultHijriAdjust;
  DateTime? _ramadanStart;
  int _sehriMargin = defaultSehriMargin;
  bool _sehriReminder = false;
  bool _iftarReminder = false;

  District get district => _district;
  double get textScale => _textScale;
  int get hijriAdjust => _hijriAdjust;

  /// হাতে বেছে নেওয়া প্রথম রোজা (UTC-চিহ্নিত তারিখ); না থাকলে null।
  DateTime? get ramadanStart => _ramadanStart;
  int get sehriMargin => _sehriMargin;
  bool get sehriReminder => _sehriReminder;
  bool get iftarReminder => _iftarReminder;

  /// রিমাইন্ডার চালু থাকা ওয়াক্তগুলো (বদলানো যায় না; setReminder ব্যবহার করুন)।
  Set<PrayerKind> get reminders => Set<PrayerKind>.unmodifiable(_reminders);

  bool isReminderOn(PrayerKind kind) => _reminders.contains(kind);

  /// নামাজ বা রমজানের যেকোনো রিমাইন্ডার চালু আছে কি না।
  bool get anyReminderOn => _reminders.isNotEmpty || _sehriReminder || _iftarReminder;

  static DateTime? _parseDate(String? text) {
    if (text == null) return null;
    final DateTime? parsed = DateTime.tryParse(text);
    if (parsed == null) return null;
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  static String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
  }

  /// ফোন থেকে সংরক্ষিত সেটিংস পড়ে। অজানা বা ভুল মান থাকলে ডিফল্ট।
  Future<void> load() async {
    final String? id = await _store.readDistrictId();
    final double? scale = await _store.readTextScale();
    final Set<String>? savedReminders = await _store.readReminders();
    final int? savedAdjust = await _store.readHijriAdjust();
    final String? savedStart = await _store.readRamadanStart();
    final int? savedMargin = await _store.readSehriMargin();
    final bool? savedSehri = await _store.readSehriReminder();
    final bool? savedIftar = await _store.readIftarReminder();

    _district = districtById(id);
    _textScale = (scale != null && textScaleOptions.contains(scale)) ? scale : 1.0;
    _reminders = <PrayerKind>{
      for (final PrayerKind k in kReminderKinds)
        if (savedReminders != null && savedReminders.contains(k.name)) k,
    };
    _hijriAdjust = (savedAdjust != null && hijriAdjustOptions.contains(savedAdjust))
        ? savedAdjust
        : defaultHijriAdjust;
    _ramadanStart = _parseDate(savedStart);
    _sehriMargin = (savedMargin != null && sehriMarginOptions.contains(savedMargin))
        ? savedMargin
        : defaultSehriMargin;
    _sehriReminder = savedSehri ?? false;
    _iftarReminder = savedIftar ?? false;
    notifyListeners();
  }

  Future<void> setDistrict(District district) async {
    _district = district;
    notifyListeners();
    await _store.writeDistrictId(district.id);
  }

  Future<void> setTextScale(double value) async {
    if (!textScaleOptions.contains(value)) {
      throw ArgumentError.value(value, 'value', 'গ্রহণযোগ্য আকার নয়');
    }
    _textScale = value;
    notifyListeners();
    await _store.writeTextScale(value);
  }

  Future<void> setHijriAdjust(int value) async {
    if (!hijriAdjustOptions.contains(value)) {
      throw ArgumentError.value(value, 'value', 'গ্রহণযোগ্য সমন্বয় নয়');
    }
    _hijriAdjust = value;
    notifyListeners();
    await _store.writeHijriAdjust(value);
  }

  /// প্রথম রোজার তারিখ হাতে ঠিক করে; null দিলে স্বয়ংক্রিয় হিসাবে ফেরে।
  Future<void> setRamadanStart(DateTime? date) async {
    _ramadanStart = date == null ? null : DateTime.utc(date.year, date.month, date.day);
    notifyListeners();
    await _store.writeRamadanStart(_ramadanStart == null ? null : _formatDate(_ramadanStart!));
  }

  Future<void> setSehriMargin(int minutes) async {
    if (!sehriMarginOptions.contains(minutes)) {
      throw ArgumentError.value(minutes, 'minutes', 'গ্রহণযোগ্য সমন্বয় নয়');
    }
    _sehriMargin = minutes;
    notifyListeners();
    await _store.writeSehriMargin(minutes);
  }

  Future<void> setSehriReminder(bool on) async {
    _sehriReminder = on;
    notifyListeners();
    await _store.writeSehriReminder(on);
  }

  Future<void> setIftarReminder(bool on) async {
    _iftarReminder = on;
    notifyListeners();
    await _store.writeIftarReminder(on);
  }

  /// একটি ওয়াক্তের রিমাইন্ডার চালু/বন্ধ। সূর্যোদয়ের রিমাইন্ডার নেই।
  Future<void> setReminder(PrayerKind kind, bool on) async {
    if (!kReminderKinds.contains(kind)) {
      throw ArgumentError.value(kind, 'kind', 'এই ওয়াক্তে রিমাইন্ডার নেই');
    }
    if (on) {
      _reminders.add(kind);
    } else {
      _reminders.remove(kind);
    }
    notifyListeners();
    await _store.writeReminders(_reminders.map((PrayerKind k) => k.name).toSet());
  }
}