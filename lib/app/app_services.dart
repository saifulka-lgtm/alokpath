import 'package:flutter/widgets.dart';

import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_downloader.dart';
import 'package:alokpath/features/audio/domain/network_gate.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/audio/domain/meaning_controller.dart';
import 'package:alokpath/features/audio/domain/meaning_speaker.dart';
import 'package:alokpath/features/explore/domain/quiz_store.dart';
import 'package:alokpath/features/explore/domain/recent_store.dart';
import 'package:alokpath/features/fast_log/domain/fast_log.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_repository.dart';
import 'package:alokpath/features/learn/domain/learn_progress.dart';
import 'package:alokpath/features/learn/domain/lesson_progress.dart';
import 'package:alokpath/features/learn/domain/short_surahs.dart';
import 'package:alokpath/features/onboarding/domain/onboarding_store.dart';
import 'package:alokpath/features/path/domain/path_models.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/qibla/domain/compass_feed.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_stores.dart';
import 'package:alokpath/features/reminders/domain/reminder_scheduler.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/settings_store.dart';
import 'package:alokpath/features/settings/domain/theme_mode_controller.dart';
import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';

/// অ্যাপের সবজায়গায় লাগে এমন সেবাগুলো এক জায়গায়।
/// টেস্টে আসল ডাটাবেসের বদলে নকল সেবা বসানো যায়।
class AppServices {
  AppServices({
    required this.quranSource,
    required this.bookmarks,
    required this.progress,
    SettingsController? settings,
    ReminderScheduler? reminderScheduler,
    CompassFeed? compassFeed,
    LearnProgressStore? learnProgress,
    LessonProgressStore? lessonProgress,
    MemorizedStore? memorized,
    KnowledgeRepository? knowledge,
    TasbihStore? tasbih,
    PrayerLogStore? prayerLog,
    FastLogStore? fastLog,
    KhatamStore? khatam,
    HabitStore? habits,
    JournalStore? journal,
    OnboardingStore? onboarding,
    QuizStore? quiz,
    RecentStore? recent,
    ThemeModeController? themeMode,
    AyahAudioController? audio,
    MeaningController? meaning,
    this.networkGate,
    this.wifiOnlyStore,
  })  : settings = settings ?? SettingsController(MemorySettingsStore()),
        reminderScheduler = reminderScheduler ?? const NoopReminderScheduler(),
        compassFeed = compassFeed ?? const NoCompassFeed(),
        learnProgress = learnProgress ?? MemoryLearnProgressStore(),
        lessonProgress = lessonProgress ?? MemoryLessonProgressStore(),
        memorized = memorized ?? MemoryMemorizedStore(),
        knowledge = knowledge ?? const EmptyKnowledgeRepository(),
        tasbih = tasbih ?? MemoryTasbihStore(),
        prayerLog = prayerLog ?? MemoryPrayerLogStore(),
        fastLog = fastLog ?? MemoryFastLogStore(),
        khatam = khatam ?? MemoryKhatamStore(),
        habits = habits ?? MemoryHabitStore(),
        journal = journal ?? MemoryJournalStore(),
        onboarding = onboarding ?? MemoryOnboardingStore(),
        quiz = quiz ?? MemoryQuizStore(),
        recent = recent ?? MemoryRecentStore(),
        themeMode = themeMode ?? ThemeModeController(MemoryThemeModeStore()),
        audio = audio ??
            AyahAudioController(
              player: const NoAyahPlayer(),
            chapters: quranSource.chapters,
            ),
        meaning =
            meaning ?? MeaningController(speaker: const NoMeaningSpeaker());

  final QuranSource quranSource;
  final BookmarkStore bookmarks;
  final ReadingProgressStore progress;
  final SettingsController settings;
  final ReminderScheduler reminderScheduler;
  final CompassFeed compassFeed;
  final LearnProgressStore learnProgress;
  final LessonProgressStore lessonProgress;
  final MemorizedStore memorized;
  final KnowledgeRepository knowledge;
  final TasbihStore tasbih;
  final PrayerLogStore prayerLog;
  final FastLogStore fastLog;
  final KhatamStore khatam;
  final HabitStore habits;
  final JournalStore journal;
  final OnboardingStore onboarding;
  final QuizStore quiz;
  final RecentStore recent;
  final ThemeModeController themeMode;
  final AyahAudioController audio;
  final MeaningController meaning;

  /// "শুধু ওয়াইফাইতে নামান"-এর জন্য। আসল অ্যাপে main.dart বসায়; টেস্টে না থাকলে সবসময় নামে।
  final NetworkGate? networkGate;
  final WifiOnlyStore? wifiOnlyStore;

  /// ফোনে জমা অডিওর ভাণ্ডার (শোনার ব্যবস্থার সাথে একই)।
  AyahAudioCache get audioCache => audio.cache;

  /// সূরা ফোনে নামানোর ব্যবস্থা।
  late final AyahAudioDownloader audioDownloader = AyahAudioDownloader(
    cache: audio.cache,
    numbering: audio.loadNumbering,
    gate: networkGate,
    wifiOnlyStore: wifiOnlyStore,
  );
}

/// সেবাগুলো স্ক্রিনে পৌঁছে দেয়। ব্যবহার: AppScope.of(context)
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final AppScope? scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope পাওয়া যায়নি');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}