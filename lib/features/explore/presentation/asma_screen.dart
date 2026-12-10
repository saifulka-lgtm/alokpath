import 'package:flutter/material.dart';

import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/explore/data/asma_ul_husna_data.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// আল্লাহর ৯৯ নাম।
class AsmaScreen extends StatelessWidget {
  const AsmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(ExploreStrings.namesTitle)),
      body: ListView.builder(
        padding: screenPadding(context),
        itemCount: kAsmaUlHusna.length + 1,
        itemBuilder: (BuildContext context, int i) {
          if (i == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(ExploreStrings.namesIntro, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 8),
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      ExploreStrings.pendingBanner,
                      style: TextStyle(color: theme.colorScheme.onErrorContainer),
                    ),
                  ),
                ),
              ],
            );
          }
          final AllahName n = kAsmaUlHusna[i - 1];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(toBnDigits('${n.number}'))),
              title: Text(n.translit),
              subtitle: Text(n.meaning),
              trailing: Text(
                n.arabic,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          );
        },
      ),
    );
  }
}