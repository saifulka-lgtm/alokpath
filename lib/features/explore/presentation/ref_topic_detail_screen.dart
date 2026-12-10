import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/verse_share.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/daily_ayah_strings.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// একটি বিষয় বা নবীর আয়াতগুলো (আরবি ও অনুবাদ), কুরআন-ডেটা থেকে।
class RefTopicDetailScreen extends StatefulWidget {
  const RefTopicDetailScreen({super.key, required this.topic});

  final RefTopic topic;

  @override
  State<RefTopicDetailScreen> createState() => _RefTopicDetailScreenState();
}

class _RefTopicDetailScreenState extends State<RefTopicDetailScreen> {
  late final AppServices _services;
  bool _loaded = false;
  Map<String, Verse> _found = const <String, Verse>{};

  @override
  void initState() {
    super.initState();
     _services = AppScope.of(context);
    _services.recent.add(widget.topic.id);
    _load();
  }

  Future<void> _load() async {
    final Set<String> wanted = widget.topic.verseKeys.toSet();
    final Set<int> chapters = <int>{
      for (final String k in wanted) int.parse(k.split(':').first),
    };
    final Map<String, Verse> found = <String, Verse>{};
    for (final int c in chapters) {
      try {
        final List<Verse> all = await _services.quranSource.verses(c);
        for (final Verse v in all) {
          if (wanted.contains(v.key)) found[v.key] = v;
        }
      } catch (_) {
        // সূরার ডেটা না পাওয়া গেলে ওই আয়াতগুলোর জায়গায় বার্তা দেখানো হয়।
      }
    }
    if (!mounted) return;
    setState(() {
      _found = found;
      _loaded = true;
    });
  }

  String _chapterName(String key) {
    final int n = int.parse(key.split(':').first);
    if (n < 1 || n > kSurahNamesBn.length) return '';
    return kSurahNamesBn[n - 1];
  }

  String _refOf(String key) {
    final List<String> p = key.split(':');
    final String name = _chapterName(key);
    final String namePart = name.isEmpty ? '' : ' $name';
    return '${AppStrings.surah}$namePart (${toBnDigits(p[0])}), '
        '${AppStrings.ayah} ${toBnDigits(p[1])}';
  }

  Future<void> _copy(String key) async {
    final Verse? v = _found[key];
    if (v == null) return;
    bool ok = true;
    try {
      await Clipboard.setData(
        ClipboardData(
          text: formatVerseForCopy(verse: v, chapterName: _chapterName(key)),
        ),
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? DailyAyahStrings.copied : DailyAyahStrings.copyFailed),
      ),
    );
  }

  Widget _verseCard(BuildContext context, String key) {
    final ThemeData theme = Theme.of(context);
    final Verse? v = _found[key];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(_refOf(key), style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (v == null)
              Text(AppStrings.verseNotDownloaded, style: theme.textTheme.bodyLarge)
            else ...<Widget>[
              Text(
                v.arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 26, height: 1.9),
              ),
              const SizedBox(height: 8),
              Text(v.translation, style: theme.textTheme.bodyLarge),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: Key('ref-copy-$key'),
                  onPressed: () => _copy(key),
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text(DailyAyahStrings.copy),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic.titleBn)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: screenPadding(context),
              children: <Widget>[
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
                for (final String key in widget.topic.verseKeys)
                  _verseCard(context, key),
              ],
            ),
    );
  }
}