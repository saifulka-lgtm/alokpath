import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_downloader.dart';
import 'package:alokpath/features/audio/domain/meaning_controller.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/verse_share.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/audio_strings.dart';
import 'package:alokpath/l10n/daily_ayah_strings.dart';
import 'package:alokpath/l10n/meaning_strings.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.chapter,
    this.focusVerseKey,
  });

  final Chapter chapter;

  /// দেওয়া থাকলে খোলার পর এই আয়াতে স্ক্রল করে যায়।
  final String? focusVerseKey;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final AppServices _services;
  late final AyahAudioController _audio;
  late final AyahAudioDownloader _dl;
  late final MeaningController _meaning;
  List<Verse>? _verses;
  Set<String> _bookmarks = <String>{};
  String? _progressKey;
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};
  int _seenErrorSerial = 0;
  int _seenMeaningErrorSerial = 0;
  String? _lastScrolled;
  bool _allCached = false;
  bool _dlWasRunning = false;

  String get _surahId => '${widget.chapter.number}';

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _audio = _services.audio;
    _dl = _services.audioDownloader;
    _meaning = _services.meaning;
    _seenErrorSerial = _audio.errorSerial;
    _seenMeaningErrorSerial = _meaning.errorSerial;
    _audio.addListener(_onAudio);
    _dl.addListener(_onDownload);
    _meaning.addListener(_onMeaning);
    _load();
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    _dl.removeListener(_onDownload);
    _meaning.removeListener(_onMeaning);
    _audio.stop();
    _meaning.stop();
    super.dispose();
  }

  /// অডিও বদলালে: নতুন ত্রুটি জানায়, আর যে আয়াত বাজছে সেখানে স্ক্রল করে।
  void _onAudio() {
    if (!mounted) return;

    if (_audio.errorSerial != _seenErrorSerial) {
      _seenErrorSerial = _audio.errorSerial;
      final String? text = _audio.errorText;
      if (text != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(text)),
        );
      }
    }

    final String? key = _audio.currentKey;
    if (key == null) {
      _lastScrolled = null;
    } else if (key != _lastScrolled) {
      _lastScrolled = key;
      final BuildContext? target = _keys[key]?.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 300),
          alignment: 0.1,
        );
      }
    }
  }

  /// অর্থ পড়ায় নতুন ত্রুটি হলে জানায় (যেমন বাংলা কণ্ঠ নেই)।
  void _onMeaning() {
    if (!mounted) return;
    if (_meaning.errorSerial != _seenMeaningErrorSerial) {
      _seenMeaningErrorSerial = _meaning.errorSerial;
      final String? text = _meaning.errorText;
      if (text != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(text)),
        );
      }
    }
  }

  /// সূরা নামানো শেষ হলে ফোনে কতটা আছে আবার দেখে; ব্যর্থ হলে জানায়।
  void _onDownload() {
    if (!mounted) return;
    if (_dl.running) {
      _dlWasRunning = _dl.activeId == _surahId;
      return;
    }
    if (!_dlWasRunning) return;
    _dlWasRunning = false;
    if (_dl.activeId == _surahId && _dl.phase == DownloadPhase.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _dl.blocked
                ? AudioStrings.wifiOnlyBlocked
                : AudioStrings.downloadPartial(_dl.failed),
          ),
        ),
      );
    }
    _refreshCached();
  }

  Future<void> _refreshCached() async {
    final List<Verse>? verses = _verses;
    if (verses == null || verses.isEmpty || !_audio.available) return;
    final int count = await _dl.cachedCount(
      verses.map((Verse v) => v.key).toList(),
    );
    if (!mounted) return;
    setState(() => _allCached = count == verses.length);
  }

  Future<void> _load() async {
    final List<Verse> verses =
        await _services.quranSource.verses(widget.chapter.number);
    final List<String> marks = await _services.bookmarks.all();
    final String? progress = await _services.progress.load();
    if (!mounted) return;

    setState(() {
      _verses = verses;
      _bookmarks = marks.toSet();
      _progressKey = progress;
      for (final Verse v in verses) {
        _keys[v.key] = GlobalKey();
      }
    });

    _refreshCached();

    final String? focus = widget.focusVerseKey;
    if (focus != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final BuildContext? target = _keys[focus]?.currentContext;
        if (target != null && target.mounted) {
          Scrollable.ensureVisible(
            target,
            duration: const Duration(milliseconds: 300),
            alignment: 0.1,
          );
        }
      });
    }
  }

  Future<void> _toggleBookmark(String verseKey) async {
    final bool nowBookmarked = await _services.bookmarks.toggle(verseKey);
    if (!mounted) return;
    setState(() {
      if (nowBookmarked) {
        _bookmarks.add(verseKey);
      } else {
        _bookmarks.remove(verseKey);
      }
    });
  }

  Future<void> _markLastRead(String verseKey) async {
    await _services.progress.save(verseKey);
    if (!mounted) return;
    setState(() => _progressKey = verseKey);
  }

  Future<void> _copyVerse(Verse verse) async {
    bool ok = true;
    try {
      await Clipboard.setData(
        ClipboardData(
          text: formatVerseForCopy(
            verse: verse,
            chapterName: widget.chapter.nameBn,
          ),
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

  /// আয়াতের তিলাওয়াত: চালানোর আগে অর্থ-পাঠ থামে।
  Future<void> _toggleAudio(String key) async {
    await _meaning.stop();
    await _audio.toggle(key);
  }

  /// পুরো সূরার তিলাওয়াত: চালানোর আগে অর্থ-পাঠ থামে।
  Future<void> _playSurah(List<Verse> verses) async {
    await _meaning.stop();
    await _audio.playQueue(verses.map((Verse v) => v.key).toList());
  }

  /// পুরো সূরা [times] বার পরপর শোনা (মুখস্থের জন্য)।
  Future<void> _repeatSurah(List<Verse> verses, int times) async {
    await _meaning.stop();
    final List<String> keys = verses.map((Verse v) => v.key).toList();
    await _audio.playQueue(<String>[
      for (int i = 0; i < times; i++) ...keys,
    ]);
  }

  /// একই আয়াত [times] বার পরপর শোনা (মুখস্থের জন্য)।
  Future<void> _repeat(String key, int times) async {
    await _meaning.stop();
    await _audio.playQueue(List<String>.filled(times, key));
  }

  /// আয়াতের অর্থ-পাঠ: চালানোর আগে তিলাওয়াত থামে।
  Future<void> _toggleMeaning(Verse verse) async {
    await _audio.stop();
    await _meaning.toggle(verse.key, verse.translation);
  }

  AudioPhase? _phaseFor(String key) {
    if (!_audio.available) return null;
    return _audio.currentKey == key ? _audio.phase : AudioPhase.idle;
  }

  bool? _meaningFor(String key) {
    if (!_meaning.visible) return null;
    return _meaning.currentKey == key;
  }

  Widget _downloadButton(List<Verse> verses) {
    final bool mine = _dl.running && _dl.activeId == _surahId;
    if (mine) {
      return IconButton(
        key: const Key('surah-download'),
        tooltip: AudioStrings.cancelDownload,
        onPressed: _dl.cancel,
        icon: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: _dl.total == 0 ? null : _dl.processed / _dl.total,
          ),
        ),
      );
    }
    if (_allCached) {
      return IconButton(
        key: const Key('surah-download'),
        tooltip: AudioStrings.downloadedAll,
        icon: const Icon(Icons.download_done),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AudioStrings.downloadedAll)),
          );
        },
      );
    }
    return IconButton(
      key: const Key('surah-download'),
      tooltip: AudioStrings.downloadSurah,
      icon: const Icon(Icons.download_for_offline_outlined),
      onPressed: _dl.running
          ? null
          : () => _dl.downloadSurah(
                _surahId,
                verses.map((Verse v) => v.key).toList(),
              ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Verse>? verses = _verses;
    final Verse? bismillah = widget.chapter.bismillah;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter.nameBn),
        actions: <Widget>[
          if (_audio.available && verses != null)
            ListenableBuilder(
              listenable: _dl,
              builder: (BuildContext context, Widget? _) => _downloadButton(verses),
            ),
          // ছোট সূরা (৩০ আয়াত পর্যন্ত) পুরোটা ৩/৫/১০ বার রিপিট।
          if (_audio.available && verses != null && verses.length <= 30)
            PopupMenuButton<int>(
              key: const Key('surah-repeat'),
              tooltip: AudioStrings.repeatSurahTooltip,
              icon: const Icon(Icons.repeat),
              onSelected: (int n) => _repeatSurah(verses, n),
              itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
                for (final int n in const <int>[3, 5, 10])
                  PopupMenuItem<int>(
                    value: n,
                    child: Text(AudioStrings.repeatTimes(n)),
                  ),
              ],
            ),
          if (_audio.available && verses != null)
            ListenableBuilder(
              listenable: _audio,
              builder: (BuildContext context, Widget? _) {
                final bool playingSurah = _audio.isActive && _audio.queueLength > 1;
                return IconButton(
                  key: const Key('surah-play'),
                  tooltip: playingSurah ? AudioStrings.stopSurah : AudioStrings.playSurah,
                  icon: Icon(
                    playingSurah
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                  ),
                  onPressed: playingSurah ? _audio.stop : () => _playSurah(verses),
                );
              },
            ),
        ],
      ),
      body: verses == null
          ? const Center(child: CircularProgressIndicator())
          : ListenableBuilder(
              listenable: Listenable.merge(<Listenable>[_audio, _dl, _meaning]),
              builder: (BuildContext context, Widget? _) {
                final bool downloading =
                    _dl.running && _dl.activeId == _surahId;
                return SingleChildScrollView(
                  padding: screenPadding(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      if (_audio.available)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            AudioStrings.credit,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      if (_meaning.visible)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            MeaningStrings.note,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      if (downloading)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  AudioStrings.downloading(_dl.processed, _dl.total),
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: _dl.total == 0
                                      ? null
                                      : _dl.processed / _dl.total,
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (bismillah != null) _BismillahCard(verse: bismillah),
                      for (final Verse v in verses)
                        _VerseTile(
                          key: _keys[v.key],
                          verse: v,
                          isBookmarked: _bookmarks.contains(v.key),
                          isLastRead: _progressKey == v.key,
                          audioPhase: _phaseFor(v.key),
                          meaningOn: _meaningFor(v.key),
                          onBookmark: () => _toggleBookmark(v.key),
                          onMarkLastRead: () => _markLastRead(v.key),
                          onCopy: () => _copyVerse(v),
                          onPlay: () => _toggleAudio(v.key),
                          onRepeat: (int n) => _repeat(v.key, n),
                          onMeaning: () => _toggleMeaning(v),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// সূরার মাথার বিসমিল্লাহ (আরবি ও অনুবাদ)। আলাদা কার্ড নয়; সূরার লেখার সাথেই থাকে।
/// আয়াত নয়, তাই নম্বর বা বুকমার্ক নেই।
class _BismillahCard extends StatelessWidget {
  const _BismillahCard({required this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: <Widget>[
          Text(
            verse.arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              height: 1.9,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (verse.translation.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              verse.translation,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 8),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _VerseTile extends StatelessWidget {
  const _VerseTile({
    super.key,
    required this.verse,
    required this.isBookmarked,
    required this.isLastRead,
    required this.audioPhase,
    required this.meaningOn,
    required this.onBookmark,
    required this.onMarkLastRead,
    required this.onCopy,
    required this.onPlay,
    required this.onRepeat,
    required this.onMeaning,
  });

  final Verse verse;
  final bool isBookmarked;
  final bool isLastRead;

  /// null হলে শোনার বোতাম দেখানো হয় না।
  final AudioPhase? audioPhase;

  /// null হলে অর্থ শোনার বোতাম দেখানো হয় না; true হলে এখন অর্থ পড়া হচ্ছে।
  final bool? meaningOn;
  final VoidCallback onBookmark;
  final VoidCallback onMarkLastRead;
  final VoidCallback onCopy;
  final VoidCallback onPlay;
  final void Function(int times) onRepeat;
  final VoidCallback onMeaning;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AudioPhase? phase = audioPhase;
    final bool? meaning = meaningOn;
    final bool isPlaying = phase == AudioPhase.playing || phase == AudioPhase.loading;
    final bool highlighted = isPlaying || meaning == true;

    return Card(
      color: highlighted
          ? scheme.tertiaryContainer
          : (isLastRead ? scheme.secondaryContainer : null),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: CircleAvatar(
                    radius: 14,
                    child: Text(
                      toBnDigits('${verse.number}'),
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (phase != null)
                        IconButton(
                          key: Key('verse-play-${verse.key}'),
                          tooltip: isPlaying
                              ? AudioStrings.stopAudio
                              : AudioStrings.playAyah,
                          icon: phase == AudioPhase.loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(
                                  phase == AudioPhase.playing
                                      ? Icons.stop
                                      : Icons.play_arrow,
                                ),
                          onPressed: onPlay,
                        ),
                      if (phase != null)
                        PopupMenuButton<int>(
                          key: Key('verse-repeat-${verse.key}'),
                          tooltip: AudioStrings.repeatTooltip,
                          icon: const Icon(Icons.repeat),
                          onSelected: onRepeat,
                          itemBuilder: (BuildContext context) =>
                              <PopupMenuEntry<int>>[
                            for (final int n in const <int>[3, 5, 10])
                              PopupMenuItem<int>(
                                value: n,
                                child: Text(AudioStrings.repeatTimes(n)),
                              ),
                          ],
                        ),
                      if (meaning != null)
                        IconButton(
                          key: Key('verse-meaning-${verse.key}'),
                          tooltip:
                              meaning ? MeaningStrings.stop : MeaningStrings.listen,
                          icon: Icon(
                            meaning ? Icons.stop : Icons.record_voice_over_outlined,
                          ),
                          onPressed: onMeaning,
                        ),
                      IconButton(
                        tooltip: DailyAyahStrings.copy,
                        icon: const Icon(Icons.copy_outlined),
                        onPressed: onCopy,
                      ),
                      IconButton(
                        tooltip: AppStrings.markLastRead,
                        icon: Icon(isLastRead ? Icons.flag : Icons.flag_outlined),
                        onPressed: onMarkLastRead,
                      ),
                      IconButton(
                        tooltip: AppStrings.bookmark,
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        ),
                        onPressed: onBookmark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              verse.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 26, height: 1.9),
            ),
            const SizedBox(height: 8),
            Text(verse.translation, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}