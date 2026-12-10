import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/features/knowledge/presentation/review_report_screen.dart';
import 'package:alokpath/l10n/review_strings.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_gate.dart';
import 'package:alokpath/features/knowledge/presentation/knowledge_detail_screen.dart';
import 'package:alokpath/l10n/knowledge_screen_strings.dart';

/// একটি বিভাগের (মাসআলা, হাদিস, দোয়া) পর্যালোচিত এন্ট্রির তালিকা।
/// এন্ট্রির `group` থাকলে বিভাগের শিরোনাম দেখায়।
class KnowledgeListScreen extends StatefulWidget {
  const KnowledgeListScreen({
    super.key,
    required this.category,
    required this.title,
    this.isEnabled,
  });

  final KnowledgeCategory category;
  final String title;

  /// টেস্টে ফ্ল্যাগ পাশ কাটাতে; না দিলে আসল ফ্ল্যাগ চলে।
  final bool Function(KnowledgeCategory)? isEnabled;

  @override
  State<KnowledgeListScreen> createState() => _KnowledgeListScreenState();
}

class _KnowledgeListScreenState extends State<KnowledgeListScreen> {
  late final AppServices _services;
  bool _loaded = false;
  List<KnowledgeEntry> _entries = const <KnowledgeEntry>[];

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _load();
  }

  Future<void> _load() async {
    final List<KnowledgeEntry> all = await _services.knowledge.load();
    final List<KnowledgeEntry> shown = visibleEntries(
      all,
      isEnabled: widget.isEnabled,
    ).where((KnowledgeEntry e) => e.category == widget.category).toList();
    if (!mounted) return;
    setState(() {
      _entries = shown;
      _loaded = true;
    });
  }

  List<Widget> _items(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Widget> items = <Widget>[];
    String? lastGroup;
    for (final KnowledgeEntry e in _entries) {
      final String? group = e.group;
      if (group != null && group != lastGroup) {
        lastGroup = group;
        items.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(group, style: theme.textTheme.titleSmall),
          ),
        );
      }
      items.add(
        Card(
          child: ListTile(
            title: Text(e.titleBn),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      KnowledgeDetailScreen(entry: e),
                ),
              );
            },
          ),
        ),
      );
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
            appBar: AppBar(
        title: Text(widget.title),
        actions: <Widget>[
          if (FeatureFlags.reviewPreview && _entries.isNotEmpty)
            IconButton(
              key: const Key('review-report'),
              tooltip: ReviewStrings.reportTooltip,
              icon: const Icon(Icons.send_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) =>
                        ReviewReportScreen(entries: _entries),
                  ),
                );
              },
            ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          KnowledgeScreenStrings.emptyTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          KnowledgeScreenStrings.emptyBody,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Text(
                      KnowledgeScreenStrings.intro,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    ..._items(context),
                  ],
                ),
    );
  }
}