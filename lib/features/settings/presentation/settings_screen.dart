import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/audio/presentation/audio_storage_card.dart';
import 'package:alokpath/features/audio/presentation/meaning_settings_card.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/prayer/presentation/district_picker.dart';
import 'package:alokpath/features/prayer/presentation/prayer_screen.dart';
import 'package:alokpath/features/reminders/data/local_notifications_scheduler.dart';
import 'package:alokpath/features/reminders/domain/reminder_plan.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/theme_mode_controller.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/hijri_strings.dart';
import 'package:alokpath/l10n/reminder_strings.dart';
import 'package:alokpath/l10n/reminder_test_strings.dart';
import 'package:alokpath/l10n/theme_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppServices services = AppScope.of(context);
    final SettingsController settings = services.settings;
    final ThemeModeController themeMode = services.themeMode;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, Widget? _) {
          return ListView(
            padding: screenPadding(context),
            children: <Widget>[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text(AppStrings.areaSetting),
                  subtitle: Text(settings.district.nameBn),
                  trailing: const Text(AppStrings.change),
                  onTap: () async {
                    final District? picked =
                        await showDistrictPicker(context, settings.district);
                    if (picked != null) {
                      await settings.setDistrict(picked);
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(AppStrings.textSizeTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      SegmentedButton<double>(
                        segments: const <ButtonSegment<double>>[
                          ButtonSegment<double>(
                            value: 1.0,
                            label: Text(AppStrings.textSizeNormal),
                          ),
                          ButtonSegment<double>(
                            value: 1.15,
                            label: Text(AppStrings.textSizeLarge),
                          ),
                          ButtonSegment<double>(
                            value: 1.3,
                            label: Text(AppStrings.textSizeXLarge),
                          ),
                        ],
                        selected: <double>{settings.textScale},
                        onSelectionChanged: (Set<double> selection) {
                          settings.setTextScale(selection.first);
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(AppStrings.textSizeNote, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(HijriStrings.adjustTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      SegmentedButton<int>(
                        segments: const <ButtonSegment<int>>[
                          ButtonSegment<int>(
                            value: -1,
                            label: Text(HijriStrings.adjustMinus),
                          ),
                          ButtonSegment<int>(
                            value: 0,
                            label: Text(HijriStrings.adjustZero),
                          ),
                          ButtonSegment<int>(
                            value: 1,
                            label: Text(HijriStrings.adjustPlus),
                          ),
                        ],
                        selected: <int>{settings.hijriAdjust},
                        onSelectionChanged: (Set<int> selection) {
                          settings.setHijriAdjust(selection.first);
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(HijriStrings.adjustNote, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          ReminderStrings.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      for (final PrayerKind kind in kReminderKinds)
                        SwitchListTile(
                          title: Text(prayerName(kind)),
                          value: settings.isReminderOn(kind),
                          onChanged: (bool on) => _onToggle(context, services, kind, on),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          ReminderStrings.note,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: themeMode,
                builder: (BuildContext context, Widget? _) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(ThemeStrings.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 12),
                          SegmentedButton<ThemeMode>(
                            segments: const <ButtonSegment<ThemeMode>>[
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                label: Text(ThemeStrings.system),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                label: Text(ThemeStrings.light),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                label: Text(ThemeStrings.dark),
                              ),
                            ],
                            selected: <ThemeMode>{themeMode.mode},
                            onSelectionChanged: (Set<ThemeMode> selection) {
                              themeMode.setMode(selection.first);
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(ThemeStrings.note, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const AudioStorageCard(),
              const MeaningSettingsCard(),
              // উন্নয়নের সময়ের পরীক্ষা: শুধু ডিবাগ বিল্ডে ও আসল ফোনের স্কেজিউলারে দেখা যায়।
              // রিলিজ APK-তে (kDebugMode = false) এটি আসে না।
              if (kDebugMode &&
                  services.reminderScheduler is LocalNotificationsScheduler) ...<Widget>[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(ReminderTestStrings.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(ReminderTestStrings.note, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () => _runTest(context, services),
                          child: const Text(ReminderTestStrings.button),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// ১ মিনিট পরে একটি পরীক্ষামূলক নোটিফিকেশন সাজায়।
Future<void> _runTest(BuildContext context, AppServices services) async {
  final LocalNotificationsScheduler scheduler =
      services.reminderScheduler as LocalNotificationsScheduler;

  final bool granted = await scheduler.requestPermission();
  if (!context.mounted) return;

  if (!granted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(ReminderStrings.permissionDenied)),
    );
    return;
  }

  await scheduler.scheduleTest();
  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text(ReminderTestStrings.scheduled)),
  );
}

/// সুইচ চালু করলে প্রথমে কারণ বলে অনুমতি চায়; অনুমতি পেলে তবেই রিমাইন্ডার চালু হয়।
Future<void> _onToggle(
  BuildContext context,
  AppServices services,
  PrayerKind kind,
  bool on,
) async {
  final SettingsController settings = services.settings;

  if (!on) {
    await settings.setReminder(kind, false);
    return;
  }

  // আগে থেকে কোনো রিমাইন্ডার চালু থাকলে অনুমতি ইতিমধ্যে নেওয়া আছে।
  if (settings.reminders.isEmpty) {
    final bool? agreed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(ReminderStrings.permissionTitle),
          content: const Text(ReminderStrings.permissionBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(ReminderStrings.notNow),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(ReminderStrings.allow),
            ),
          ],
        );
      },
    );
    if (agreed != true) return;
  }

  final bool granted = await services.reminderScheduler.requestPermission();
  if (!context.mounted) return;

  if (!granted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(ReminderStrings.permissionDenied)),
    );
    return;
  }
  await settings.setReminder(kind, true);
}