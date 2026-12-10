import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/islamic_days/domain/islamic_days.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/l10n/hijri_strings.dart';
import 'package:alokpath/l10n/islamic_days_strings.dart';

/// ইসলামিক দিবসের তালিকা: আগামী তারিখ ও আর কত দিন বাকি।
class IslamicDaysScreen extends StatelessWidget {
  const IslamicDaysScreen({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  String _dateLine(DateTime d) {
    return '${HijriStrings.weekdays[d.weekday % 7]}, '
        '${toBnDigits('${d.day}')} '
        '${HijriStrings.gregorianMonths[d.month - 1]} '
        '${toBnDigits('${d.year}')}';
  }

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = AppScope.of(context).settings;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text(IslamicDaysStrings.title)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, Widget? _) {
          final DateTime today = (now ?? bangladeshNow)();
          final List<UpcomingDay> items =
              upcomingDays(today, adjustDays: settings.hijriAdjust);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(IslamicDaysStrings.intro, style: text.bodyMedium),
              const SizedBox(height: 12),
              for (final UpcomingDay u in items)
                Card(
                  key: Key('islamic-day-${u.day.id}'),
                  child: ListTile(
                    title: Text(u.day.name),
                    subtitle: Text(_dateLine(u.date)),
                    trailing: Text(
                      u.daysLeft == 0
                          ? IslamicDaysStrings.today
                          : IslamicDaysStrings.left(toBnDigits('${u.daysLeft}')),
                      key: Key('islamic-left-${u.day.id}'),
                      style: text.titleSmall,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(IslamicDaysStrings.note, style: text.bodySmall),
            ],
          );
        },
      ),
    );
  }
}