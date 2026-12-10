import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/dua/domain/daily_dua.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/dua/presentation/dua_detail_screen.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/audio_strings.dart';
import 'package:alokpath/l10n/dua_today_strings.dart';

/// দোয়া-পাতার ওপরে প্রতিদিনের একটি দোয়া। পাঠ না পাওয়া গেলে কিছুই দেখায় না।
class TodaysDuaCard extends StatefulWidget {
  const TodaysDuaCard({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<TodaysDuaCard> createState() => _TodaysDuaCardState();
}

class _TodaysDuaCardState extends State<TodaysDuaCard> {
  late AppServices _services;
  late AyahAudioController _audio;
  late Dua _dua;
  List<Verse> _verses = const <Verse>[];
  bool _started = false;
  int _seenErrorSerial = 0;
  bool _mine = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _services = AppScope.of(context);
    _audio = _services.audio;
    _dua = dailyDua((widget.now ?? DateTime.now)());
    _seenErrorSerial = _audio.errorSerial;
    _audio.addListener(_onAudio);
    _load();
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    if (_playingThis) _audio.stop();
    super.dispose();
  }

  bool get _playingThis {
    final String? key = _audio.currentKey;
    return _audio.isActive && key != null && _dua.verseKeys.contains(key);
  }

  void _onAudio() {
    if (!mounted) return;
    final String? playing = _audio.currentKey;
    if (playing != null && !_dua.verseKeys.contains(playing)) _mine = false;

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

  Future<void> _load() async {
    try {
      final List<Verse> all =
          await _services.quranSource.verses(_dua.chapterNumber);
      final Set<String> wanted = _dua.verseKeys.toSet();
      final List<Verse> found =
          all.where((Verse v) => wanted.contains(v.key)).toList();
      if (found.isEmpty || !mounted) return;
      setState(() => _verses = found);
    } catch (_) {
      // কুরআন-ডেটা না পড়া গেলে কার্ডটি দেখানো হয় না।
    }
  }

  Future<void> _play() async {
    await _services.meaning.stop();
    if (_playingThis) {
      await _audio.stop();
      return;
    }
    _mine = true;
    await _audio.playQueue(_dua.verseKeys);
  }

  void _open() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => DuaDetailScreen(dua: _dua),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_verses.isEmpty) return const SizedBox.shrink();

    final ThemeData theme = Theme.of(context);
    final bool reviewed = _dua.reviewStatus == ReviewStatus.reviewed;

    return Card(
      key: const Key('todays-dua'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(DuaTodayStrings.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(_dua.titleBn, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (int i = 0; i < _verses.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 24),
              Text(
                _verses[i].arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 24, height: 1.9),
              ),
              const SizedBox(height: 6),
              Text(_verses[i].translation, style: theme.textTheme.bodyLarge),
            ],
            const SizedBox(height: 4),
            Text(_dua.referenceBn, style: theme.textTheme.bodySmall),
            Text(
              '${AppStrings.reviewLabel}: '
              '${reviewed ? AppStrings.reviewDone : AppStrings.reviewNone}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                if (_audio.available)
                  ListenableBuilder(
                    listenable: _audio,
                    builder: (BuildContext context, Widget? _) {
                      final bool on = _playingThis;
                      return TextButton.icon(
                        key: const Key('todays-dua-play'),
                        onPressed: _play,
                        icon: Icon(on ? Icons.stop : Icons.play_arrow),
                        label: Text(
                          on ? AudioStrings.stopAudio : AudioStrings.playShort,
                        ),
                      );
                    },
                  ),
                TextButton.icon(
                  key: const Key('todays-dua-open'),
                  onPressed: _open,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text(DuaTodayStrings.openFull),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}