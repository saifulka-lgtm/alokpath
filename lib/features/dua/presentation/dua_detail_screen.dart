import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/audio_strings.dart';
import 'package:alokpath/l10n/dua_today_strings.dart';

class DuaDetailScreen extends StatefulWidget {
  const DuaDetailScreen({super.key, required this.dua});

  final Dua dua;

  @override
  State<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends State<DuaDetailScreen> {
  late final AppServices _services;
  late final AyahAudioController _audio;
  bool _loaded = false;
  List<Verse> _verses = const <Verse>[];
  int _seenErrorSerial = 0;
  bool _mine = false;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _services = AppScope.of(context);
    _audio = _services.audio;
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
    return _audio.isActive && key != null && widget.dua.verseKeys.contains(key);
  }

  void _onAudio() {
    if (!mounted) return;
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

  Future<void> _play() async {
    await _services.meaning.stop();
    if (_playingThis) {
      await _audio.stop();
      return;
    }
    _mine = true;
    await _audio.playQueue(widget.dua.verseKeys);
  }

  /// পুরো আয়াত-তালিকা [times] বার পরপর বাজায় (মুখস্থের জন্য)।
  Future<void> _repeat(int times) async {
    await _services.meaning.stop();
    _mine = true;
    final List<String> all = <String>[
      for (int i = 0; i < times; i++) ...widget.dua.verseKeys,
    ];
    await _audio.playQueue(all);
  }

  Future<void> _load() async {
    final List<Verse> all =
        await _services.quranSource.verses(widget.dua.chapterNumber);
    final Set<String> wanted = widget.dua.verseKeys.toSet();
    final List<Verse> found =
        all.where((Verse v) => wanted.contains(v.key)).toList();
    if (!mounted) return;
    setState(() {
      _verses = found;
      _loaded = true;
    });
  }

  Widget _listenRow() {
    return ListenableBuilder(
      listenable: _audio,
      builder: (BuildContext context, Widget? _) {
        final bool on = _playingThis;
        return Row(
          children: <Widget>[
            FilledButton.tonalIcon(
              key: const Key('dua-listen'),
              onPressed: _play,
              icon: Icon(on ? Icons.stop : Icons.play_arrow),
              label: Text(on ? AudioStrings.stopAudio : AudioStrings.playShort),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<int>(
              key: const Key('dua-repeat'),
              tooltip: AudioStrings.repeatTooltip,
              icon: const Icon(Icons.repeat),
              onSelected: _repeat,
              itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
                for (final int n in const <int>[3, 5, 10])
                  PopupMenuItem<int>(
                    value: n,
                    child: Text(AudioStrings.repeatTimes(n)),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Dua dua = widget.dua;
    final bool reviewed = dua.reviewStatus == ReviewStatus.reviewed;
    final bool canListen = _audio.available && _verses.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.duaTitle),
        actions: <Widget>[
          if (canListen)
            ListenableBuilder(
              listenable: _audio,
              builder: (BuildContext context, Widget? _) {
                final bool on = _playingThis;
                return IconButton(
                  key: const Key('dua-play'),
                  tooltip: on ? AudioStrings.stopAudio : DuaTodayStrings.playTooltip,
                  icon: Icon(on ? Icons.stop_circle_outlined : Icons.play_circle_outline),
                  onPressed: _play,
                );
              },
            ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: screenPadding(context),
              children: <Widget>[
                Text(dua.titleBn, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(dua.referenceBn, style: theme.textTheme.bodyMedium),
                if (dua.isPartOfVerse) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(AppStrings.partialNote, style: theme.textTheme.bodySmall),
                ],
                if (canListen) ...<Widget>[
                  const SizedBox(height: 12),
                  _listenRow(),
                ],
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _verses.isEmpty
                        ? Text(
                            AppStrings.verseNotDownloaded,
                            style: theme.textTheme.bodyLarge,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (int i = 0; i < _verses.length; i++) ...<Widget>[
                                if (i > 0) const Divider(height: 24),
                                Text(
                                  _verses[i].arabic,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 26, height: 1.9),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _verses[i].translation,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Icon(
                      reviewed ? Icons.verified_outlined : Icons.info_outline,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${AppStrings.reviewLabel}: '
                      '${reviewed ? AppStrings.reviewDone : AppStrings.reviewNone}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}