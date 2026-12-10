import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/meaning_controller.dart';
import 'package:alokpath/l10n/meaning_strings.dart';

/// সেটিংসে "আয়াতের অর্থ পড়ে শোনানো" সুইচ। ব্যবস্থা না থাকলে কিছু দেখায় না।
class MeaningSettingsCard extends StatelessWidget {
  const MeaningSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final MeaningController m = AppScope.of(context).meaning;
    if (!m.available) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);

    return ListenableBuilder(
      listenable: m,
      builder: (BuildContext context, Widget? _) {
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SwitchListTile(
                    key: const Key('meaning-switch'),
                    title: const Text(MeaningStrings.settingTitle),
                    subtitle: const Text(MeaningStrings.settingNote),
                    value: m.enabled,
                    onChanged: m.setEnabled,
                  ),
                  if (m.enabled && m.voiceOk == false)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Text(
                        MeaningStrings.voiceMissing,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}