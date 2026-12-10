import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/daily_ayah/presentation/daily_ayah_card.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/features/search/presentation/quran_search_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final AppServices _services;
  List<Chapter>? _chapters;
  String? _progressKey;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _load();
  }

  Future<void> _load() async {
    final List<Chapter> chapters = await _services.quranSource.chapters();
    final String? progress = await _services.progress.load();
    if (!mounted) return;
    setState(() {
      _chapters = chapters;
      _progressKey = progress;
    });
  }

  Future<void> _reloadProgress() async {
    final String? progress = await _services.progress.load();
    if (!mounted) return;
    setState(() => _progressKey = progress);
  }

  Future<void> _open(Chapter chapter, {String? focusVerseKey}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(chapter: chapter, focusVerseKey: focusVerseKey),
      ),
    );
    await _reloadProgress();
  }

  Future<void> _openSearch() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const QuranSearchScreen(),
      ),
    );
    // খোঁজা থেকে রিডারে গিয়ে "পড়া শেষ" দিলে এখানে হালনাগাদ হবে।
    await _reloadProgress();
  }

  /// শেষ পড়ার সূরা ও আয়াত নম্বর। না থাকলে বা বোঝা না গেলে null।
  ({Chapter chapter, int verse})? _lastRead() {
    final String? key = _progressKey;
    final List<Chapter>? chapters = _chapters;
    if (key == null || chapters == null) return null;

    final List<String> parts = key.split(':');
    if (parts.length != 2) return null;
    final int? chapterNumber = int.tryParse(parts[0]);
    final int? verse = int.tryParse(parts[1]);
    if (chapterNumber == null || verse == null) return null;

    for (final Chapter c in chapters) {
      if (c.number == chapterNumber) return (chapter: c, verse: verse);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Chapter>? chapters = _chapters;
    final ({Chapter chapter, int verse})? last = _lastRead();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.quranTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.quranSearch,
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
          ),
        ],
      ),
      body: chapters == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  color: scheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      AppStrings.sampleBanner,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
                ),
                const DailyAyahCard(),
                if (last != null)
                  Card(
                    color: scheme.primaryContainer,
                    child: ListTile(
                      leading: const Icon(Icons.bookmark_added_outlined),
                      title: Text(
                        '${AppStrings.lastRead}: ${AppStrings.surah} ${last.chapter.nameBn}, '
                        '${AppStrings.ayah} ${toBnDigits('${last.verse}')}',
                      ),
                      trailing: const Text(AppStrings.continueReading),
                      onTap: () => _open(last.chapter, focusVerseKey: _progressKey),
                    ),
                  ),
                const SizedBox(height: 8),
                for (final Chapter c in chapters)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(toBnDigits('${c.number}')),
                      ),
                      title: Text(c.nameBn),
                      subtitle: Text('${toBnDigits('${c.versesCount}')} ${AppStrings.ayah}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(c),
                    ),
                  ),
              ],
            ),
    );
  }
}