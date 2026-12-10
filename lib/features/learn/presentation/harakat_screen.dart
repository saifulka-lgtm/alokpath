import 'package:flutter/material.dart';

import 'package:alokpath/features/learn/domain/harakat.dart';
import 'package:alokpath/l10n/learn_strings.dart';

class HarakatScreen extends StatelessWidget {
  const HarakatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(LearnStrings.harakatTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                LearnStrings.harakatIntro,
                style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
              ),
            ),
          ),
          for (final Harakah h in kHarakat)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 72,
                      child: Text(
                        h.sample,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(fontSize: 40, height: 1.6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(h.nameBn, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(h.shapeBn, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text(h.soundBn, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}