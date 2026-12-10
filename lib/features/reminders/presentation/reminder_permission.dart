import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/l10n/reminder_strings.dart';

/// রিমাইন্ডার চালুর আগে কারণ বলে অনুমতি চায়। অনুমতি পেলে true।
/// আগে থেকে কোনো রিমাইন্ডার চালু থাকলে অনুমতি ইতিমধ্যে নেওয়া আছে, তাই কারণের বার্তা আসে না।
Future<bool> ensureReminderPermission(BuildContext context, AppServices services) async {
  if (!services.settings.anyReminderOn) {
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
    if (agreed != true) return false;
  }

  final bool granted = await services.reminderScheduler.requestPermission();
  if (!context.mounted) return false;

  if (!granted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(ReminderStrings.permissionDenied)),
    );
    return false;
  }
  return true;
}