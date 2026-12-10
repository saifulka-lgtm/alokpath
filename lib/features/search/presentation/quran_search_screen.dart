import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/features/search/domain/quran_search_index.dart';
import 'package:alokpath/features/search/domain/search_text.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/search_strings.dart';

class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  late final AppServices _services;
  QuranSearchIndex? _index;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _buildIndex();
  }

  Future<void> _buildIndex() async {
    final QuranSearchIndex index = await QuranSearchIndex.build(_services.quranSource);
    if (!mounted) return;
    setState(() => _index = index);
  }

  void _open(SearchHit hit) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(chapter: hit.chapter, focusVerseKey: hit.verse?.key),
      ),
    );
  }

  Widget _tile(SearchHit hit, bool arabicQuery) {
    final Chapter c = hit.chapter;
    final Verse? v = hit.verse;

    if (v == null) {
      return ListTile(
        leading: CircleAvatar(child: Text(toBnDigits('${c.number}'))),
        title: Text('${AppStrings.surah} ${c.nameBn}'),
        subtitle: Text('${toBnDigits('${c.versesCount}')} ${AppStrings.ayah}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(hit),
      );
    }

    return ListTile(
      title: Text('${c.nameBn} ${toBnDigits('${c.number}:${v.number}')}'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (arabicQuery)
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                v.arabic,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 20, height: 1.6),
              ),
            ),
          Text(v.translation, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _open(hit),
    );
  }

  Widget _results(ThemeData theme) {
    final QuranSearchIndex? index = _index;
    if (index == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final String trimmed = _query.trim();
    if (trimmed.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(SearchStrings.help, style: theme.textTheme.bodyMedium),
      );
    }

    final SearchResult result = index.search(trimmed);
    if (result.hits.isEmpty) {
      return Center(
        child: Text(SearchStrings.noResult, style: theme.textTheme.bodyLarge),
      );
    }

    final bool arabicQuery = isArabicText(trimmed);
    return ListView(
      children: <Widget>[
        if (result.approximate)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              SearchStrings.approximate,
              key: const Key('search-approximate'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(
            SearchStrings.resultCount(toBnDigits('${result.total}')),
            style: theme.textTheme.labelLarge,
          ),
        ),
        if (result.truncated)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              SearchStrings.truncated(toBnDigits('${result.hits.length}')),
              style: theme.textTheme.bodySmall,
            ),
          ),
        for (final SearchHit hit in result.hits) _tile(hit, arabicQuery),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.quranSearch)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Card(
              color: scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  AppStrings.sampleBanner,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: SearchStrings.hint,
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (String value) => setState(() => _query = value),
            ),
          ),
          Expanded(child: _results(theme)),
        ],
      ),
    );
  }
}