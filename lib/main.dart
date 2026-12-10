import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/database/app_database.dart';
import 'package:alokpath/features/audio/data/connectivity_network_gate.dart';
import 'package:alokpath/features/audio/data/file_ayah_audio_cache.dart';
import 'package:alokpath/features/audio/data/flutter_tts_meaning_speaker.dart';
import 'package:alokpath/features/audio/data/just_audio_ayah_player.dart';
import 'package:alokpath/features/audio/data/shared_prefs_meaning_prefs.dart';
import 'package:alokpath/features/audio/data/shared_prefs_wifi_only_store.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_numbering.dart';
import 'package:alokpath/features/audio/domain/meaning_controller.dart';
import 'package:alokpath/features/explore/data/shared_prefs_quiz_store.dart';
import 'package:alokpath/features/explore/data/shared_prefs_recent_store.dart';
import 'package:alokpath/features/fast_log/data/shared_prefs_fast_log_store.dart';
import 'package:alokpath/features/khatam/data/shared_prefs_khatam_store.dart';
import 'package:alokpath/features/knowledge/data/asset_knowledge_repository.dart';
import 'package:alokpath/features/learn/data/shared_prefs_learn_progress_store.dart';
import 'package:alokpath/features/learn/data/shared_prefs_lesson_progress_store.dart';
import 'package:alokpath/features/learn/data/shared_prefs_memorized_store.dart';
import 'package:alokpath/features/onboarding/data/shared_prefs_onboarding_store.dart';
import 'package:alokpath/features/path/data/shared_prefs_path_stores.dart';
import 'package:alokpath/features/prayer/presentation/prayer_screen.dart';
import 'package:alokpath/features/prayer_log/data/shared_prefs_prayer_log_store.dart';
import 'package:alokpath/features/qibla/data/precise_compass_feed.dart';
import 'package:alokpath/features/quran/data/asset_quran_source.dart';
import 'package:alokpath/features/quran/data/bookmark_repository.dart';
import 'package:alokpath/features/quran/data/reading_progress_repository.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/reminders/data/local_notifications_scheduler.dart';
import 'package:alokpath/features/reminders/domain/reminder_coordinator.dart';
import 'package:alokpath/features/settings/data/shared_prefs_settings_store.dart';
import 'package:alokpath/features/settings/data/shared_prefs_theme_mode_store.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/theme_mode_controller.dart';
import 'package:alokpath/features/tasbih/data/shared_prefs_tasbih_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final Database db = await AppDatabase.open();

  final SettingsController settings =
      SettingsController(SharedPrefsSettingsStore());
  await settings.load();

  final ThemeModeController themeMode =
      ThemeModeController(SharedPrefsThemeModeStore());
  await themeMode.load();

  final LocalNotificationsScheduler scheduler = LocalNotificationsScheduler();

  // assets/quran/ এ কুরআনের ফাইল থাকলে সেটা, না থাকলে নমুনা।
  final AssetQuranSource assetSource = AssetQuranSource();
  final QuranSource quranSource = await assetSource.isAvailable()
      ? assetSource
      : const SampleQuranSource();

  // শোনা আয়াতের অডিও ফোনের ভেতরে জমা রাখার জায়গা (কারী অনুযায়ী আলাদা ফোল্ডার)।
  AyahAudioCache audioCache = MemoryAyahAudioCache();
  try {
    final Directory base = await getApplicationSupportDirectory();
    audioCache = FileAyahAudioCache(
      Directory('${base.path}${Platform.pathSeparator}ayah_audio'
          '${Platform.pathSeparator}$kAudioEdition'),
    );
  } catch (_) {
    // জায়গা না পেলে জমা ছাড়াই চলবে।
  }
  final MeaningController meaning = MeaningController(
    speaker: FlutterTtsMeaningSpeaker(),
    prefs: SharedPrefsMeaningPrefsStore(),
  );
  await meaning.load();

  final AppServices services = AppServices(
    quranSource: quranSource,
    bookmarks: BookmarkRepository(db),
    progress: ReadingProgressRepository(db),
    settings: settings,
    reminderScheduler: scheduler,
    compassFeed: const PreciseCompassFeed(),
    learnProgress: SharedPrefsLearnProgressStore(),
    lessonProgress: SharedPrefsLessonProgressStore(),
    memorized: SharedPrefsMemorizedStore(),
    knowledge: AssetKnowledgeRepository(),
    tasbih: SharedPrefsTasbihStore(),
    prayerLog: SharedPrefsPrayerLogStore(),
    fastLog: SharedPrefsFastLogStore(),
    khatam: SharedPrefsKhatamStore(),
    habits: SharedPrefsHabitStore(),
    journal: SharedPrefsJournalStore(),
    onboarding: SharedPrefsOnboardingStore(),
    quiz: SharedPrefsQuizStore(),
    recent: SharedPrefsRecentStore(),
    themeMode: themeMode,
    audio: AyahAudioController(
      player: JustAudioAyahPlayer(),
      chapters: quranSource.chapters,
      cache: audioCache,
    ),
    meaning: meaning,
    networkGate: const ConnectivityNetworkGate(),
    wifiOnlyStore: const SharedPrefsWifiOnlyStore(),
  );

  // অ্যাপ খুললেই পরের ৭ দিনের রিমাইন্ডার নতুন করে সাজানো হয়।
  ReminderCoordinator(
    settings: settings,
    scheduler: scheduler,
    nameOf: prayerName,
  ).start();

  final bool seenIntro = await services.onboarding.seen();

  runApp(AlokpathApp(services: services, showOnboarding: !seenIntro));
}