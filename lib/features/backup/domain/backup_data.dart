import 'dart:convert';

import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/path/domain/path_models.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';
import 'package:alokpath/l10n/backup_strings.dart';

/// ব্যাকআপে রাখা ব্যবহারকারীর নিজের তথ্য। লেখা (JSON) থেকে আসা মান যাচাই করে নেওয়া হয়।
class BackupData {
  const BackupData({
    this.bookmarks = const <String>[],
    this.lastRead,
    this.memorized = const <int>[],
    this.lessons = const <String>[],
    this.districtId,
    this.textScale,
    this.hijriAdjust,
    this.ramadanStart,
    this.sehriMargin,
    this.tasbihCount,
    this.tasbihTarget,
    this.prayerLog = const <String, List<int>>{},
    this.fastDays = const <String>[],
    this.khatamStart,
    this.khatamDays,
    this.khatamDone,
    this.habits = const <String>[],
  });

  static const String appId = 'alokpath';
  static const int version = 1;

  /// নতুনগুলো আগে।
  final List<String> bookmarks;
  final String? lastRead;
  final List<int> memorized;
  final List<String> lessons;
  final String? districtId;
  final double? textScale;
  final int? hijriAdjust;

  /// "yyyy-MM-dd"।
  final String? ramadanStart;
  final int? sehriMargin;

  /// তাসবিহের সংখ্যা ও লক্ষ্য।
  final int? tasbihCount;
  final int? tasbihTarget;

  /// তারিখ ("yyyy-MM-dd") -> পড়া ওয়াক্তের ক্রম (০=ফজর … ৪=এশা)।
  final Map<String, List<int>> prayerLog;

  /// রোজা রাখা দিনগুলো ("yyyy-MM-dd")।
  final List<String> fastDays;

  /// খতম পরিকল্পনা: শুরুর তারিখ ("yyyy-MM-dd"), মোট দিন, পড়া পারা।
  final String? khatamStart;
  final int? khatamDays;
  final int? khatamDone;

  /// "আমার পথ"-এর বেছে নেওয়া অভ্যাস (সর্বোচ্চ ৩টি)।
  /// ভাবনার খাতা ও দিনের টিক ইচ্ছা করেই ব্যাকআপে নেই।
  final List<String> habits;

  static final RegExp _lessonId = RegExp(r'^[a-z0-9-]{1,64}$');
  static final RegExp _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static const int _maxBookmarks = 5000;
  static const int _maxDays = 3660;

  /// "yyyy-MM-dd" ঠিক আসল তারিখ কি না (যেমন ১৩তম মাস বা ৪৫ তারিখ বাদ)।
  static bool _isRealDate(String s) {
    if (!_isoDate.hasMatch(s)) return false;
    final int y = int.parse(s.substring(0, 4));
    final int m = int.parse(s.substring(5, 7));
    final int d = int.parse(s.substring(8, 10));
    if (m < 1 || m > 12 || d < 1) return false;
    final DateTime t = DateTime.utc(y, m, d);
    return t.year == y && t.month == m && t.day == d;
  }

  String encode({DateTime? now}) {
    final DateTime t = now ?? DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final Map<String, Object?> map = <String, Object?>{
      'app': appId,
      'version': version,
      'createdOn': '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}',
      'bookmarks': bookmarks,
      if (lastRead != null) 'lastRead': lastRead,
      'memorized': memorized,
      'lessons': lessons,
      if (districtId != null) 'districtId': districtId,
      if (textScale != null) 'textScale': textScale,
      if (hijriAdjust != null) 'hijriAdjust': hijriAdjust,
      if (ramadanStart != null) 'ramadanStart': ramadanStart,
      if (sehriMargin != null) 'sehriMargin': sehriMargin,
      if (tasbihCount != null) 'tasbihCount': tasbihCount,
      if (tasbihTarget != null) 'tasbihTarget': tasbihTarget,
      'prayerLog': prayerLog,
      'fastDays': fastDays,
      if (khatamStart != null && khatamDays != null && khatamDone != null) ...<String, Object?>{
        'khatamStart': khatamStart,
        'khatamDays': khatamDays,
        'khatamDone': khatamDone,
      },
      if (habits.isNotEmpty) 'habits': habits,
    };
    return jsonEncode(map);
  }

  /// ভুল লেখা হলে [FormatException] ছোঁড়ে; বার্তা সরাসরি ব্যবহারকারীকে দেখানো যায়।
  static BackupData decode(String text) {
    final int start = text.indexOf('{');
    final int end = text.lastIndexOf('}');
    if (start == -1 || end <= start) {
      throw const FormatException(BackupStrings.notBackup);
    }
    final Object? raw;
    try {
      raw = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      throw const FormatException(BackupStrings.notBackup);
    }
    if (raw is! Map<String, dynamic> || raw['app'] != appId) {
      throw const FormatException(BackupStrings.notBackup);
    }
    final Object? v = raw['version'];
    if (v is! int || v < 1) {
      throw const FormatException(BackupStrings.notBackup);
    }
    if (v > version) {
      throw const FormatException(BackupStrings.tooNew);
    }

    final List<String> bookmarks = <String>[];
    final Object? rawBookmarks = raw['bookmarks'];
    if (rawBookmarks is List<dynamic>) {
      for (final Object? e in rawBookmarks) {
        if (bookmarks.length >= _maxBookmarks) break;
        if (e is String && isValidVerseKey(e) && !bookmarks.contains(e)) {
          bookmarks.add(e);
        }
      }
    }

    final Set<int> memorized = <int>{};
    final Object? rawMemorized = raw['memorized'];
    if (rawMemorized is List<dynamic>) {
      for (final Object? e in rawMemorized) {
        if (e is int && e >= 1 && e <= 114) memorized.add(e);
      }
    }

    final List<String> lessons = <String>[];
    final Object? rawLessons = raw['lessons'];
    if (rawLessons is List<dynamic>) {
      for (final Object? e in rawLessons) {
        if (e is String && _lessonId.hasMatch(e) && !lessons.contains(e)) {
          lessons.add(e);
        }
      }
    }

    final Map<String, List<int>> prayerLog = <String, List<int>>{};
    final Object? rawLog = raw['prayerLog'];
    if (rawLog is Map<String, dynamic>) {
      for (final MapEntry<String, dynamic> e in rawLog.entries) {
        if (prayerLog.length >= _maxDays) break;
        if (!_isRealDate(e.key)) continue;
        final Object? value = e.value;
        if (value is! List<dynamic>) continue;
        final Set<int> indexes = <int>{};
        for (final Object? i in value) {
          if (i is int && i >= 0 && i < Salah.values.length) indexes.add(i);
        }
        if (indexes.isNotEmpty) prayerLog[e.key] = indexes.toList()..sort();
      }
    }

    final Set<String> fastDays = <String>{};
    final Object? rawFast = raw['fastDays'];
    if (rawFast is List<dynamic>) {
      for (final Object? e in rawFast) {
        if (fastDays.length >= _maxDays) break;
        if (e is String && _isRealDate(e)) fastDays.add(e);
      }
    }

    KhatamPlan? khatam;
    final Object? kStart = raw['khatamStart'];
    final Object? kDays = raw['khatamDays'];
    final Object? kDone = raw['khatamDone'];
    if (kStart is String && kDays is int && kDone is int) {
      khatam = KhatamPlan.safe(kStart, kDays, kDone);
    }

    // অভ্যাস: শুধু লেখা (String) নেওয়া হয়; ফাঁকা বাদ, একই নাম একবার, সর্বোচ্চ ৩টি।
    final List<String> habits = <String>[];
    final Object? rawHabits = raw['habits'];
    if (rawHabits is List<dynamic>) {
      habits.addAll(sanitizeHabits(rawHabits.whereType<String>()));
    }

    final Object? lastRead = raw['lastRead'];
    final Object? district = raw['districtId'];
    final Object? scale = raw['textScale'];
    final Object? adjust = raw['hijriAdjust'];
    final Object? ramadan = raw['ramadanStart'];
    final Object? margin = raw['sehriMargin'];
    final Object? tCount = raw['tasbihCount'];
    final Object? tTarget = raw['tasbihTarget'];

    return BackupData(
      bookmarks: bookmarks,
      lastRead: (lastRead is String && isValidVerseKey(lastRead)) ? lastRead : null,
      memorized: memorized.toList()..sort(),
      lessons: lessons,
      districtId: (district is String && district.isNotEmpty && district.length <= 64)
          ? district
          : null,
      textScale: (scale is num && SettingsController.textScaleOptions.contains(scale.toDouble()))
          ? scale.toDouble()
          : null,
      hijriAdjust: (adjust is int && SettingsController.hijriAdjustOptions.contains(adjust))
          ? adjust
          : null,
      ramadanStart: (ramadan is String && _isRealDate(ramadan)) ? ramadan : null,
      sehriMargin: (margin is int && SettingsController.sehriMarginOptions.contains(margin))
          ? margin
          : null,
      tasbihCount: (tCount is int && tCount >= 0 && tCount <= TasbihState.maxCount)
          ? tCount
          : null,
      tasbihTarget: (tTarget is int && TasbihState.targetOptions.contains(tTarget))
          ? tTarget
          : null,
      prayerLog: prayerLog,
      fastDays: fastDays.toList()..sort(),
      khatamStart: khatam?.startKey,
      khatamDays: khatam?.days,
      khatamDone: khatam?.juzDone,
      habits: habits,
    );
  }
}