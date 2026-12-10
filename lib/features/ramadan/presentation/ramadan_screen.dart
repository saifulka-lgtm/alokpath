import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/ramadan/domain/ramadan_plan.dart';
import 'package:alokpath/features/reminders/presentation/reminder_permission.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/hijri_strings.dart';
import 'package:alokpath/l10n/ramadan_strings.dart';

String _fullDate(DateTime d) {
  return '${HijriStrings.weekdays[d.weekday % 7]}, ${toBnDigits('${d.day}')} '
      '${HijriStrings.gregorianMonths[d.month - 1]} ${toBnDigits('${d.year}')}';
}

String _shortDate(DateTime d) {
  return '${HijriStrings.weekdaysShort[d.weekday % 7]}, ${toBnDigits('${d.day}')} '
      '${HijriStrings.gregorianMonths[d.month - 1]}';
}

class RamadanScreen extends StatelessWidget {
  const RamadanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppServices services = AppScope.of(context);
    final SettingsController settings = services.settings;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.ramadan)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, Widget? _) {
          final DateTime now = bangladeshNow();
          final DateTime today = DateTime.utc(now.year, now.month, now.day);
          final DateTime auto =
              ramadanStartAuto(bdToday: now, hijriAdjust: settings.hijriAdjust);
          final DateTime start = ramadanStart(
            bdToday: now,
            hijriAdjust: settings.hijriAdjust,
            manual: settings.ramadanStart,
          );
          final bool isManual = start != auto;
          final List<RamadanDay> days = buildRamadanDays(
            district: settings.district,
            start: start,
            sehriMarginMinutes: settings.sehriMargin,
          );
          final int todayIndex = today.difference(start).inDays;
          final bool inRamadan = todayIndex >= 0 && todayIndex < days.length;

          return ListView(
            padding: screenPadding(context),
            children: <Widget>[
              // প্রথম রোজা।
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(RamadanStrings.startTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(_fullDate(start), style: theme.textTheme.headlineSmall),
                      Text(
                        isManual ? RamadanStrings.startManual : RamadanStrings.startAuto,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          OutlinedButton(
                            onPressed: () => _pickStart(context, settings, auto, start),
                            child: const Text(RamadanStrings.setStart),
                          ),
                          if (settings.ramadanStart != null)
                            TextButton(
                              onPressed: () => settings.setRamadanStart(null),
                              child: const Text(RamadanStrings.resetStart),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(RamadanStrings.approxNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),

              // আজকের অবস্থা।
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: inRamadan
                      ? _todayContent(theme, days[todayIndex])
                      : Text(
                          todayIndex < 0
                              ? RamadanStrings.startsIn(toBnDigits('${-todayIndex}'))
                              : RamadanStrings.todayTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // সেহরির সমন্বয়।
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(RamadanStrings.marginTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          for (final int m in SettingsController.sehriMarginOptions)
                            ChoiceChip(
                              label: Text(
                                m == 0
                                    ? RamadanStrings.marginZero
                                    : RamadanStrings.marginMinutes(toBnDigits('$m')),
                              ),
                              selected: settings.sehriMargin == m,
                              onSelected: (_) => settings.setSehriMargin(m),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(RamadanStrings.marginNote, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // রিমাইন্ডার।
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          RamadanStrings.remindersTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      SwitchListTile(
                        title: const Text(RamadanStrings.sehriReminder),
                        value: settings.sehriReminder,
                        onChanged: (bool on) => _toggle(context, services, true, on),
                      ),
                      SwitchListTile(
                        title: const Text(RamadanStrings.iftarReminder),
                        value: settings.iftarReminder,
                        onChanged: (bool on) => _toggle(context, services, false, on),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          RamadanStrings.remindersNote,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ৩০ দিনের তালিকা।
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(RamadanStrings.listTitle, style: theme.textTheme.titleMedium),
              ),
              Card(
                child: Column(
                  children: <Widget>[
                    for (final RamadanDay d in days)
                      ListTile(
                        selected: inRamadan && d.number == todayIndex + 1,
                        leading: CircleAvatar(child: Text(toBnDigits('${d.number}'))),
                        title: Text(_shortDate(d.date)),
                        subtitle: Text(
                          '${RamadanStrings.sehriShort} ${formatClock12(d.sehriEnd)}'
                          ' • ${RamadanStrings.iftar} ${formatClock12(d.iftar)}',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _todayContent(ThemeData theme, RamadanDay day) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          RamadanStrings.roza(toBnDigits('${day.number}')),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(RamadanStrings.sehriEnd, style: theme.textTheme.bodySmall),
                  Text(
                    formatClock12(day.sehriEnd),
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(RamadanStrings.iftar, style: theme.textTheme.bodySmall),
                  Text(
                    formatClock12(day.iftar),
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> _pickStart(
  BuildContext context,
  SettingsController settings,
  DateTime auto,
  DateTime current,
) async {
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: current,
    firstDate: auto.subtract(const Duration(days: manualStartToleranceDays)),
    lastDate: auto.add(const Duration(days: manualStartToleranceDays)),
    helpText: RamadanStrings.pickerHelp,
  );
  if (picked == null) return;
  await settings.setRamadanStart(DateTime.utc(picked.year, picked.month, picked.day));
}

Future<void> _toggle(
  BuildContext context,
  AppServices services,
  bool isSehri,
  bool on,
) async {
  final SettingsController settings = services.settings;

  if (on) {
    final bool ok = await ensureReminderPermission(context, services);
    if (!ok) return;
  }
  if (isSehri) {
    await settings.setSehriReminder(on);
  } else {
    await settings.setIftarReminder(on);
  }
}