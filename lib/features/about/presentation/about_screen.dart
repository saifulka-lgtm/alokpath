import 'package:flutter/material.dart';

import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/legal/presentation/legal_doc_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/legal_strings.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext _) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.about)),
      body: ListView(
        padding: screenPadding(context),
        children: <Widget>[
          Text(AppStrings.appName, style: theme.textTheme.headlineMedium),
          Text(AppStrings.tagline, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(AppStrings.aboutStatus, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          // তথ্য ও নীতির তিনটি পাতা: সবার ওপরে, যাতে সহজে চোখে পড়ে।
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text(LegalStrings.openPrivacy),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(
                    context,
                    const LegalDocScreen(
                      title: LegalStrings.privacyTitle,
                      intro: LegalStrings.privacyIntro,
                      sections: LegalStrings.privacySections,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: const Text(LegalStrings.openSources),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(
                    context,
                    const LegalDocScreen(
                      title: LegalStrings.sourcesTitle,
                      intro: LegalStrings.sourcesIntro,
                      sections: LegalStrings.sourcesSections,
                      links: LegalStrings.sourceLinks,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text(AppStrings.licenses),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: AppStrings.appName,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          const _Section(
            title: AppStrings.creditsTitle,
            lines: <String>[
              AppStrings.creditsQuran,
              AppStrings.creditsPrayer,
              AppStrings.creditsReviewer,
            ],
          ),
          const _Section(
            title: AppStrings.privacyTitle,
            lines: <String>[LegalStrings.aboutPrivacyShort],
          ),
          const _Section(
            title: AppStrings.policyTitle,
            lines: <String>[AppStrings.policyBody],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final String line in lines) ...<Widget>[
              Text(line, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    );
  }
}