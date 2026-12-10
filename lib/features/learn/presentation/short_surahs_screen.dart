import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/learn/domain/short_surahs.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/short_surah_strings.dart';

/// ছোট সূরার তালিকা: পড়া ও মুখস্থের হিসাব।
class ShortSurahsScreen extends StatefulWidget {
  const ShortSurahsScreen({super.key});

  @override
  State<ShortSurahsScreen> createState() => _ShortSurahsScreenState();
}

class _ShortSurahsScreenState extends State<ShortSurahsScreen> {
  late final AppServices _services;
  List<Chapter>? _chapters;
  Set<int> _memorized = <int>{};

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _load();
  }

  Future<void> _load() async {
    List<Chapter> chapters;
    try {
      chapters = pickShortSurahs(await _services.quranSource.chapters());
    } catch (_) {
      chapters = <Chapter>[];
    }
    final Set<int> memorized = await _services.memorized.load();
    if (!mounted) return;
    setState(() {
      _chapters = chapters;
      _memorized = memorized;
    });
  }

  Future<void> _toggle(Chapter chapter) async {
    final bool nowOn = await _services.memorized.toggle(chapter.number);
    if (!mounted) return;
    setState(() {
      if (nowOn) {
        _memorized.add(chapter.number);
      } else {
        _memorized.remove(chapter.number);
      }
    });
  }

  Future<void> _open(Chapter chapter) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ReaderScreen(chapter: chapter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Chapter>? chapters = _chapters;

    return Scaffold(
      appBar: AppBar(title: const Text(ShortSurahStrings.cardTitle)),
      body: chapters == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(ShortSurahStrings.intro, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(ShortSurahStrings.note, style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                if (chapters.isEmpty)
                  Text(ShortSurahStrings.empty, style: theme.textTheme.bodyMedium)
                else ...<Widget>[
                  Text(
                    ShortSurahStrings.progress(
                      toBnDigits('${chapters.where((Chapter c) => _memorized.contains(c.number)).length}'),
                      toBnDigits('${chapters.length}'),
                    ),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  for (final Chapter c in chapters)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(toBnDigits('${c.number}')),
                        ),
                        title: Text(c.nameBn),
                        subtitle: Text(
                          '${toBnDigits('${c.versesCount}')} ${AppStrings.ayah}',
                        ),
                        trailing: IconButton(
                          tooltip: _memorized.contains(c.number)
                              ? ShortSurahStrings.unmarkTooltip
                              : ShortSurahStrings.markTooltip,
                          icon: Icon(
                            _memorized.contains(c.number)
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: _memorized.contains(c.number)
                                ? theme.colorScheme.primary
                                : null,
                          ),
                          onPressed: () => _toggle(c),
                        ),
                        onTap: () => _open(c),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}