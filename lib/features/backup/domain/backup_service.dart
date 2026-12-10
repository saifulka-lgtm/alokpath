import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/backup/domain/backup_data.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/path/domain/path_models.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.bookmarksAdded,
    required this.memorizedAdded,
    required this.lessonsAdded,
    this.prayerDaysAdded = 0,
    this.fastDaysAdded = 0,
    this.khatamRestored = false,
    this.habitsRestored = false,
  });

  final int bookmarksAdded;
  final int memorizedAdded;
  final int lessonsAdded;

  /// যে কয়টি দিনে নামাজের নতুন চিহ্ন যোগ হয়েছে।
  final int prayerDaysAdded;

  /// নতুন যোগ হওয়া রোজার দিন।
  final int fastDaysAdded;

  /// খতম পরিকল্পনা ফিরে এসেছে কি না (আগে থেকে পরিকল্পনা থাকলে ফেরানো হয় না)।
  final bool khatamRestored;

  /// "আমার পথ"-এর অভ্যাস ফিরে এসেছে কি না (আগে থেকে অভ্যাস বাছা থাকলে ফেরানো হয় না)।
  final bool habitsRestored;
}

/// অ্যাপের সেবাগুলো থেকে ব্যাকআপ নেয় এবং ব্যাকআপ থেকে ফিরিয়ে আনে।
class BackupService {
  const BackupService(this.services);

  final AppServices services;

  static String _iso(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
  }

  Future<BackupData> collect() async {
    final DateTime? ramadan = services.settings.ramadanStart;
    final TasbihState tasbih = await services.tasbih.load();
    final Map<String, Set<Salah>> log = await services.prayerLog.all();
    final Set<String> fast = await services.fastLog.load();
    final KhatamPlan? khatam = await services.khatam.load();
    final List<String> habits = await services.habits.loadHabits();
    return BackupData(
      bookmarks: await services.bookmarks.all(),
      lastRead: await services.progress.load(),
      memorized: (await services.memorized.load()).toList()..sort(),
      lessons: (await services.lessonProgress.loadCompleted()).toList()..sort(),
      districtId: services.settings.district.id,
      textScale: services.settings.textScale,
      hijriAdjust: services.settings.hijriAdjust,
      ramadanStart: ramadan == null ? null : _iso(ramadan),
      sehriMargin: services.settings.sehriMargin,
      tasbihCount: tasbih.count,
      tasbihTarget: tasbih.target,
      prayerLog: <String, List<int>>{
        for (final MapEntry<String, Set<Salah>> e in log.entries)
          if (e.value.isNotEmpty)
            e.key: (e.value.map((Salah s) => s.index).toList()..sort()),
      },
      fastDays: fast.toList()..sort(),
      khatamStart: khatam?.startKey,
      khatamDays: khatam?.days,
      khatamDone: khatam?.juzDone,
      habits: habits,
    );
  }

  /// যোগ করে; আগের কিছু মোছে না। সেটিংস ব্যাকআপের মানে বদলে যায়।
  Future<BackupRestoreResult> restore(BackupData data) async {
    // বুকমার্ক: পুরনোটা আগে যোগ করলে নতুনটা শেষে এসে তালিকার মাথায় থাকে।
    final List<String> existing = await services.bookmarks.all();
    int bookmarksAdded = 0;
    for (final String key in data.bookmarks.reversed) {
      if (!existing.contains(key)) {
        await services.bookmarks.toggle(key);
        bookmarksAdded++;
      }
    }

    if (data.lastRead != null && await services.progress.load() == null) {
      await services.progress.save(data.lastRead!);
    }

    final Set<int> memorizedNow = await services.memorized.load();
    int memorizedAdded = 0;
    for (final int n in data.memorized) {
      if (!memorizedNow.contains(n)) {
        await services.memorized.toggle(n);
        memorizedAdded++;
      }
    }

    final Set<String> lessonsNow = await services.lessonProgress.loadCompleted();
    int lessonsAdded = 0;
    for (final String id in data.lessons) {
      if (!lessonsNow.contains(id)) {
        await services.lessonProgress.markCompleted(id);
        lessonsAdded++;
      }
    }

    // তাসবিহ: এখনকার সংখ্যা ০ হলেই ব্যাকআপের সংখ্যা বসে।
    if (data.tasbihCount != null || data.tasbihTarget != null) {
      final TasbihState now = await services.tasbih.load();
      if (now.count == 0) {
        await services.tasbih.save(
          TasbihState.safe(
            count: data.tasbihCount ?? 0,
            target: data.tasbihTarget ?? now.target,
          ),
        );
      }
    }

    // নামাজের হিসাব: দিনের ভেতরে যোগ হয়, কিছু মোছে না।
    int prayerDaysAdded = 0;
    for (final MapEntry<String, List<int>> e in data.prayerLog.entries) {
      final Set<Salah> have = await services.prayerLog.load(e.key);
      bool changed = false;
      for (final int i in e.value) {
        final Salah s = Salah.values[i];
        if (!have.contains(s)) {
          await services.prayerLog.toggle(e.key, s);
          changed = true;
        }
      }
      if (changed) prayerDaysAdded++;
    }

    final Set<String> fastNow = await services.fastLog.load();
    int fastDaysAdded = 0;
    for (final String day in data.fastDays) {
      if (!fastNow.contains(day)) {
        await services.fastLog.toggle(day);
        fastDaysAdded++;
      }
    }

    // খতম পরিকল্পনা: এখন কোনো পরিকল্পনা না থাকলেই ফেরানো হয়।
    bool khatamRestored = false;
    if (data.khatamStart != null &&
        data.khatamDays != null &&
        data.khatamDone != null &&
        await services.khatam.load() == null) {
      final KhatamPlan? plan = KhatamPlan.safe(
        data.khatamStart!,
        data.khatamDays!,
        data.khatamDone!,
      );
      if (plan != null) {
        await services.khatam.save(plan);
        khatamRestored = true;
      }
    }

    // আমার পথের অভ্যাস: এখন কোনো অভ্যাস বাছা না থাকলেই ফেরানো হয়।
    bool habitsRestored = false;
    if (data.habits.isNotEmpty && (await services.habits.loadHabits()).isEmpty) {
      await services.habits.saveHabits(sanitizeHabits(data.habits));
      habitsRestored = true;
    }

    if (data.districtId != null) {
      await services.settings.setDistrict(districtById(data.districtId));
    }
    if (data.textScale != null) {
      await services.settings.setTextScale(data.textScale!);
    }
    if (data.hijriAdjust != null) {
      await services.settings.setHijriAdjust(data.hijriAdjust!);
    }
    if (data.ramadanStart != null) {
      await services.settings.setRamadanStart(DateTime.parse(data.ramadanStart!));
    }
    if (data.sehriMargin != null) {
      await services.settings.setSehriMargin(data.sehriMargin!);
    }

    return BackupRestoreResult(
      bookmarksAdded: bookmarksAdded,
      memorizedAdded: memorizedAdded,
      lessonsAdded: lessonsAdded,
      prayerDaysAdded: prayerDaysAdded,
      fastDaysAdded: fastDaysAdded,
      khatamRestored: khatamRestored,
      habitsRestored: habitsRestored,
    );
  }
}