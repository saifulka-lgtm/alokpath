import 'dart:async';

import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/prayer/presentation/district_picker.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/prayer_extra_strings.dart';
import 'package:alokpath/l10n/ramadan_strings.dart';

String prayerName(PrayerKind kind) {
  return switch (kind) {
    PrayerKind.fajr => AppStrings.fajr,
    PrayerKind.sunrise => AppStrings.sunrise,
    PrayerKind.dhuhr => AppStrings.dhuhr,
    PrayerKind.asr => AppStrings.asr,
    PrayerKind.maghrib => AppStrings.maghrib,
    PrayerKind.isha => AppStrings.isha,
  };
}

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  final PrayerCalculator _calculator = const PrayerCalculator();

  late final SettingsController _settings;
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _settings = AppScope.of(context).settings;
    _settings.addListener(_onSettingsChanged);
    _now = bangladeshNow();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (!mounted) return;
      setState(() => _now = bangladeshNow());
    });
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  Future<void> _pickDistrict() async {
    final District? picked = await showDistrictPicker(context, _settings.district);
    if (picked == null) return;
    await _settings.setDistrict(picked);
  }

  String _forbiddenLabel(ForbiddenKind kind) {
    switch (kind) {
      case ForbiddenKind.afterSunrise:
        return PrayerExtraStrings.afterSunrise;
      case ForbiddenKind.beforeDhuhr:
        return PrayerExtraStrings.beforeDhuhr;
      case ForbiddenKind.beforeSunset:
        return PrayerExtraStrings.beforeSunset;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final District district = _settings.district;

    final DayPrayerTimes today = _calculator.timesFor(district, _now);
    final NextPrayer next = _calculator.nextPrayer(district, _now);
    final Duration remaining = next.time.difference(_now);
    final List<ForbiddenWindow> forbidden = forbiddenWindows(today);
    final ForbiddenWindow? activeWindow = activeForbidden(forbidden, _now);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.prayerTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(district.nameBn),
              subtitle: const Text(AppStrings.area),
              trailing: const Text(AppStrings.change),
              onTap: _pickDistrict,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  Text(
                    AppStrings.nextPrayer,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prayerName(next.kind),
                    style: theme.textTheme.headlineMedium,
                  ),
                  Text(
                    formatClock12(next.time),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    formatCountdown(remaining),
                    style: theme.textTheme.displaySmall,
                  ),
                  Text(
                    AppStrings.remaining,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: <Widget>[
                for (final PrayerEntry e in today.entries) ...<Widget>[
                  // সাহরীর শেষ ফজরের ঠিক আগে; এটা ওয়াক্ত নয়।
                  if (e.kind == PrayerKind.fajr)
                    ListTile(
                      title: const Text(PrayerExtraStrings.sahriEnd),
                      trailing: Text(
                        formatClock12(today.sahriEnd),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  // সূর্যাস্ত মাগরিবের ঠিক আগে দেখানো হয়; এটা ওয়াক্ত নয়।
                  if (e.kind == PrayerKind.maghrib)
                    ListTile(
                      title: const Text(RamadanStrings.sunset),
                      trailing: Text(
                        formatClock12(today.sunset),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ListTile(
                    selected: e.kind == next.kind && e.time == next.time,
                    title: Text(prayerName(e.kind)),
                    trailing: Text(
                      formatClock12(e.time),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            // এখন নিষিদ্ধ সময় চললে পুরো কার্ড লালচে হয় (ইমাম সাহেবের পরামর্শ)।
            color: activeWindow != null ? scheme.errorContainer : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    PrayerExtraStrings.forbiddenTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (activeWindow != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      PrayerExtraStrings.forbiddenNow,
                      key: const Key('forbidden-now'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  for (final ForbiddenWindow w in forbidden)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${_forbiddenLabel(w.kind)}: '
                        '${formatClock12(w.start)} – ${formatClock12(w.end)}'
                        '${identical(w, activeWindow) ? PrayerExtraStrings.nowTag : ''}',
                        style: identical(w, activeWindow)
                            ? theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: scheme.onErrorContainer,
                              )
                            : theme.textTheme.bodyMedium,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    PrayerExtraStrings.forbiddenNote,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.prayerNote,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}