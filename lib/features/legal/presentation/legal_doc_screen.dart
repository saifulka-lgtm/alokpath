import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:alokpath/core/insets.dart';
import 'package:alokpath/l10n/legal_strings.dart';

/// লিংক খোলার কাজ। পরীক্ষায় নকল দেওয়া যায়; ঠিকমতো খুললে true দেয়।
typedef LinkOpener = Future<bool> Function(Uri uri);

Future<bool> _launchExternal(Uri uri) {
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// শিরোনাম, ভূমিকা ও কয়েকটি অংশ দেখানোর সাধারণ স্ক্রিন।
/// গোপনীয়তা নীতি ও উৎস-স্বীকৃতি দুটোই এটি ব্যবহার করে।
class LegalDocScreen extends StatelessWidget {
  const LegalDocScreen({
    super.key,
    required this.title,
    required this.intro,
    required this.sections,
    this.links = const <LegalLink>[],
    this.opener,
  });

  final String title;
  final String intro;
  final List<LegalSection> sections;

  /// দেওয়া থাকলে সবার শেষে "লিংক" কার্ডে ক্লিকযোগ্য সারি হিসেবে আসে।
  final List<LegalLink> links;

  /// null হলে ফোনের ব্রাউজারে খোলে।
  final LinkOpener? opener;

  Future<void> _open(BuildContext context, LegalLink link) async {
    bool ok;
    try {
      ok = await (opener ?? _launchExternal)(Uri.parse(link.url));
    } catch (_) {
      ok = false;
    }
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${LegalStrings.linkOpenFailed} ${link.display}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: screenPadding(context),
        children: <Widget>[
          Text(intro, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          for (final LegalSection section in sections)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(section.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final String line in section.lines) ...<Widget>[
                      Text(line, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 6),
                    ],
                  ],
                ),
              ),
            ),
          if (links.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(LegalStrings.linksTitle, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    for (final LegalLink link in links)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.open_in_new),
                        title: Text(link.label),
                        subtitle: Text(link.display),
                        onTap: () => _open(context, link),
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