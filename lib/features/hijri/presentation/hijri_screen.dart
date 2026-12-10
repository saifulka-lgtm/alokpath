import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/hijri/domain/bangla_calendar.dart';
import 'package:alokpath/features/hijri/domain/hijri_calendar.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/hijri_strings.dart';

/// তিন ধরনের তারিখের আলাদা রং (ইমাম সাহেবের পরামর্শ): ইংরেজি নীল, বাংলা কমলা, হিজরি সবুজ।
Color gregorianColor(Brightness b) =>
    b == Brightness.dark ? const Color(0xFF7FB2FF) : const Color(0xFF1456B8);
Color banglaColor(Brightness b) =>
    b == Brightness.dark ? const Color(0xFFFFB066) : const Color(0xFFC25400);
Color hijriColor(Brightness b) =>
    b == Brightness.dark ? const Color(0xFF6FD0A6) : const Color(0xFF14724F);

String _formatHijri(HijriDate h) {
  return '${toBnDigits('${h.day}')} ${HijriStrings.hijriMonths[h.month - 1]} '
      '${toBnDigits('${h.year}')}';
}

String _formatBangla(BanglaDate b) {
  return '${toBnDigits('${b.day}')} ${HijriStrings.banglaMonths[b.month - 1]} '
      '${toBnDigits('${b.year}')}';
}

class HijriScreen extends StatefulWidget {
  const HijriScreen({super.key});

  @override
  State<HijriScreen> createState() => _HijriScreenState();
}

class _HijriScreenState extends State<HijriScreen> {
  /// দেখানো মাসের ১ তারিখ (UTC-চিহ্নিত)।
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final DateTime now = bangladeshNow();
    _month = DateTime.utc(now.year, now.month, 1);
  }

  void _move(int delta) {
    setState(() {
      _month = DateTime.utc(_month.year, _month.month + delta, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = AppScope.of(context).settings;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.hijri)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, Widget? _) {
          final int adjust = settings.hijriAdjust;
          final DateTime today = bangladeshNow();
          final HijriDate todayHijri = hijriFromGregorian(today, adjustDays: adjust);

          final int daysInMonth = DateTime.utc(_month.year, _month.month + 1, 0).day;
          final int leading = _month.weekday % 7; // রবিবার = ০
          final HijriDate firstH = hijriFromGregorian(_month, adjustDays: adjust);
          final HijriDate lastH = hijriFromGregorian(
            DateTime.utc(_month.year, _month.month, daysInMonth),
            adjustDays: adjust,
          );
          final String range = firstH == lastH || (firstH.month == lastH.month && firstH.year == lastH.year)
              ? '${HijriStrings.hijriMonths[firstH.month - 1]} ${toBnDigits('${firstH.year}')}'
              : '${HijriStrings.hijriMonths[firstH.month - 1]} ${toBnDigits('${firstH.year}')} – '
                  '${HijriStrings.hijriMonths[lastH.month - 1]} ${toBnDigits('${lastH.year}')}';

          final List<Widget> cells = <Widget>[
            for (int i = 0; i < leading; i++) const SizedBox.shrink(),
            for (int d = 1; d <= daysInMonth; d++)
              _DayCell(
                gregorianDay: d,
                hijri: hijriFromGregorian(
                  DateTime.utc(_month.year, _month.month, d),
                  adjustDays: adjust,
                ),
                bangla: banglaFromGregorian(DateTime.utc(_month.year, _month.month, d)),
                isToday: today.year == _month.year &&
                    today.month == _month.month &&
                    today.day == d,
              ),
          ];

          return ListView(
            padding: screenPadding(context),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(HijriStrings.todayTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatHijri(todayHijri)} ${HijriStrings.hijriSuffix}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: hijriColor(theme.brightness),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${HijriStrings.weekdays[today.weekday % 7]}, '
                        '${toBnDigits('${today.day}')} '
                        '${HijriStrings.gregorianMonths[today.month - 1]} '
                        '${toBnDigits('${today.year}')}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: gregorianColor(theme.brightness),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatBangla(banglaFromGregorian(today))} ${HijriStrings.banglaSuffix}',
                        key: const Key('today-bangla'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: banglaColor(theme.brightness),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  IconButton(
                    tooltip: HijriStrings.prevMonth,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _move(-1),
                  ),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        Text(
                          '${HijriStrings.gregorianMonths[_month.month - 1]} '
                          '${toBnDigits('${_month.year}')}',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(range, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: HijriStrings.nextMonth,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _move(1),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const _Legend(),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  for (final String w in HijriStrings.weekdaysShort)
                    Expanded(
                      child: Center(
                        child: Text(w, style: theme.textTheme.labelMedium),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.7,
                children: cells,
              ),
              const SizedBox(height: 12),
              Text(HijriStrings.approxNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(HijriStrings.banglaNote, style: theme.textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.gregorianDay,
    required this.hijri,
    required this.bangla,
    required this.isToday,
  });

  final int gregorianDay;
  final HijriDate hijri;
  final BanglaDate bangla;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    // মাসের প্রথম দিনে হিজরি মাসের নাম, বাকি দিনে শুধু তারিখ।
    final String hijriLabel = hijri.day == 1
        ? HijriStrings.hijriMonths[hijri.month - 1]
        : toBnDigits('${hijri.day}');

    final String banglaLabel = bangla.day == 1
        ? HijriStrings.banglaMonths[bangla.month - 1]
        : toBnDigits('${bangla.day}');

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isToday ? scheme.primaryContainer : null,
        borderRadius: BorderRadius.circular(8),
      ),
      // বড় লেখায় ঘরের ভেতরে ছোট হয়ে এঁটে যায়, কাটা পড়ে না।
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              toBnDigits('$gregorianDay'),
              style: theme.textTheme.titleSmall?.copyWith(
                color: gregorianColor(theme.brightness),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              banglaLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: banglaColor(theme.brightness),
              ),
            ),
            Text(
              hijriLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: hijriColor(theme.brightness),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// তিন তারিখের রঙের চাবি: ইংরেজি (কালো/সাদা), বাংলা (তৃতীয় রঙ), হিজরি (মূল রঙ)।
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    Widget item(String label, Color color) => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.circle, size: 10, color: color),
            const SizedBox(width: 4),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 4,
      children: <Widget>[
        item(HijriStrings.legendGregorian, gregorianColor(theme.brightness)),
        item(HijriStrings.legendBangla, banglaColor(theme.brightness)),
        item(HijriStrings.legendHijri, hijriColor(theme.brightness)),
      ],
    );
  }
}
