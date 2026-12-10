import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/daily_ayah/domain/daily_ayah.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/verse_share.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/audio_strings.dart';
import 'package:alokpath/l10n/daily_ayah_strings.dart';

/// কুরআন ট্যাবের ওপরে প্রতিদিনের একটি আয়াত। আয়াত পাওয়া না গেলে কিছুই দেখায় না।
class DailyAyahCard extends StatefulWidget {
  const DailyAyahCard({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<DailyAyahCard> createState() => _DailyAyahCardState();
}

class _DailyAyahCardState extends State<DailyAyahCard> {
  late AppServices _services;
  late AyahAudioController _audio;
  Chapter? _chapter;
  Verse? _verse;
  bool _started = false;
  int _seenErrorSerial = 0;

  /// এই কার্ডের বোতামে চালানো হয়েছে কি না (ত্রুটির বার্তা একবারই দেখাতে)।
  bool _mine = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _services = AppScope.of(context);
    _audio = _services.audio;
    _seenErrorSerial = _audio.errorSerial;
    _audio.addListener(_onAudio);
    _load(_services);
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    final String? key = _verse?.key;
    if (key != null && _audio.currentKey == key) _audio.stop();
    super.dispose();
  }

  /// অডিওর ত্রুটি হলে (এই কার্ড থেকে চালালে) একবার জানায়।
  void _onAudio() {
    if (!mounted) return;
    final String? playing = _audio.currentKey;
    if (playing != null && playing != _verse?.key) _mine = false;

    if (_audio.errorSerial != _seenErrorSerial) {
      _seenErrorSerial = _audio.errorSerial;
      final String? text = _audio.errorText;
      if (_mine && text != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(text)),
        );
      }
      _mine = false;
    }
  }

  Future<void> _load(AppServices services) async {
    final String key = dailyAyahKey((widget.now ?? DateTime.now)());
    final int chapterNumber = int.parse(key.split(':').first);
    try {
      final List<Chapter> chapters = await services.quranSource.chapters();
      Chapter? chapter;
      for (final Chapter c in chapters) {
        if (c.number == chapterNumber) chapter = c;
      }
      if (chapter == null) return;
      final List<Verse> verses = await services.quranSource.verses(chapterNumber);
      Verse? verse;
      for (final Verse v in verses) {
        if (v.key == key) verse = v;
      }
      if (verse == null || !mounted) return;
      setState(() {
        _chapter = chapter;
        _verse = verse;
      });
    } catch (_) {
      // কুরআন-ডেটা না পড়া গেলে কার্ডটি দেখানো হয় না।
    }
  }

  Future<void> _copy() async {
    final Verse? v = _verse;
    final Chapter? c = _chapter;
    if (v == null || c == null) return;
    bool ok = true;
    try {
      await Clipboard.setData(
        ClipboardData(text: formatVerseForCopy(verse: v, chapterName: c.nameBn)),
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

  Future<void> _play() async {
    final Verse? v = _verse;
    if (v == null) return;
    await _services.meaning.stop();
    _mine = true;
    await _audio.toggle(v.key);
  }

  void _open() {
    final Verse? v = _verse;
    final Chapter? c = _chapter;
    if (v == null || c == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(chapter: c, focusVerseKey: v.key),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Verse? v = _verse;
    final Chapter? c = _chapter;
    if (v == null || c == null) return const SizedBox.shrink();

    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      key: const Key('daily-ayah'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(DailyAyahStrings.title, style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              v.arabic,
              key: const Key('daily-ayah-arabic'),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 24, height: 1.9),
            ),
            const SizedBox(height: 8),
            Text(
              v.translation,
              key: const Key('daily-ayah-translation'),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              verseReferenceBn(c.nameBn, v),
              key: const Key('daily-ayah-ref'),
              style: text.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                if (_audio.available)
                  ListenableBuilder(
                    listenable: _audio,
                    builder: (BuildContext context, Widget? _) {
                      final bool on = _audio.currentKey == v.key;
                      return TextButton.icon(
                        key: const Key('daily-ayah-play'),
                        onPressed: _play,
                        icon: Icon(on ? Icons.stop : Icons.play_arrow),
                        label: Text(
                          on ? AudioStrings.stopAudio : AudioStrings.playShort,
                        ),
                      );
                    },
                  ),
                TextButton.icon(
                  key: const Key('daily-ayah-copy'),
                  onPressed: _copy,
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text(DailyAyahStrings.copy),
                ),
                TextButton.icon(
                  key: const Key('daily-ayah-open'),
                  onPressed: _open,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text(DailyAyahStrings.openSurah),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}