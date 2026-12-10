import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/features/knowledge/presentation/review_note_card.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/l10n/audio_strings.dart';
import 'package:alokpath/l10n/knowledge_screen_strings.dart';
import 'package:alokpath/l10n/knowledge_strings.dart';

/// একটি এন্ট্রির পূর্ণ লেখা, উৎস-স্বীকৃতি ও পর্যালোচনার তথ্য।
/// কুরআনের আয়াত হলে "শুনুন" ও "বারবার শুনুন" বাটন থাকে।
class KnowledgeDetailScreen extends StatefulWidget {
  const KnowledgeDetailScreen({super.key, required this.entry});

  final KnowledgeEntry entry;

  @override
  State<KnowledgeDetailScreen> createState() => _KnowledgeDetailScreenState();
}

class _KnowledgeDetailScreenState extends State<KnowledgeDetailScreen> {
  late final AppServices _services;
  late final AyahAudioController _audio;
  bool _started = false;
  bool _mine = false;
  int _seenErrorSerial = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _services = AppScope.of(context);
    _audio = _services.audio;
    _seenErrorSerial = _audio.errorSerial;
    _audio.addListener(_onAudio);
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    if (_mine && _audio.isActive) _audio.stop();
    super.dispose();
  }

  List<String> get _keys => widget.entry.quranKeys;

  void _onAudio() {
    if (!mounted) return;
    if (_audio.errorSerial != _seenErrorSerial) {
      _seenErrorSerial = _audio.errorSerial;
      final String? text = _audio.errorText;
      if (_mine && text != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      }
      _mine = false;
    }
  }

  bool get _playingThis {
    final String? key = _audio.currentKey;
    return _mine && _audio.isActive && key != null && _keys.contains(key);
  }

  Future<void> _play() async {
    await _services.meaning.stop();
    if (_playingThis) {
      await _audio.stop();
      return;
    }
    _mine = true;
    await _audio.playQueue(_keys);
  }

  /// পুরো আয়াত-তালিকা [times] বার পরপর বাজায় (মুখস্থের জন্য)।
  Future<void> _repeat(int times) async {
    await _services.meaning.stop();
    _mine = true;
    final List<String> all = <String>[
      for (int i = 0; i < times; i++) ..._keys,
    ];
    await _audio.playQueue(all);
  }

  Widget _audioControls(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: _audio,
      builder: (BuildContext context, Widget? _) {
        final bool on = _playingThis;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                FilledButton.tonalIcon(
                  key: const Key('knowledge-play'),
                  onPressed: _play,
                  icon: Icon(on ? Icons.stop : Icons.play_arrow),
                  label: Text(on ? AudioStrings.stopAudio : AudioStrings.playShort),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<int>(
                  key: const Key('knowledge-repeat'),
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
            ),
            const SizedBox(height: 6),
            Text(KnowledgeScreenStrings.ayahAudioNote, style: theme.textTheme.bodySmall),
            Text(AudioStrings.credit, style: theme.textTheme.bodySmall),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final KnowledgeEntry entry = widget.entry;
    final ThemeData theme = Theme.of(context);
    final String? reviewer = entry.reviewer;
    final String? reviewedOn = entry.reviewedOn;
    final String? arabic = entry.arabic;
    final bool unreviewed = entry.reviewStatus != ReviewStatus.reviewed;
    final bool canListen = _audio.available && _keys.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(entry.titleBn)),
      body: ListView(
        padding: screenPadding(context),
        children: <Widget>[
          if (unreviewed) ...<Widget>[
            Container(
              key: const Key('knowledge-preview-badge'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                KnowledgeScreenStrings.previewBadge,
                style: TextStyle(
                  color: theme.colorScheme.onErrorContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(entry.titleBn, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (arabic != null) ...<Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  arabic,
                  key: const Key('knowledge-arabic'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 26, height: 1.9),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (canListen) ...<Widget>[
            _audioControls(context),
            const SizedBox(height: 12),
          ],
          SelectableText(entry.bodyBn, style: theme.textTheme.bodyLarge),
          if (FeatureFlags.reviewPreview) ...<Widget>[
          const SizedBox(height: 16),
          ReviewNoteCard(entryId: entry.id),
          ],
          const Divider(height: 32),
          Text(
            KnowledgeScreenStrings.sourcesHeading,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          for (final KnowledgeSource s in entry.sources) ...<Widget>[
            Text(s.citationBn, style: theme.textTheme.bodyMedium),
            if (s.licenseNote != null)
              Text(
                '${KnowledgeStrings.license}: ${s.licenseNote}',
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 8),
          ],
          if (reviewer != null && reviewedOn != null)
            Text(
              KnowledgeScreenStrings.reviewedBy(reviewer, toBnDigits(reviewedOn)),
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }
}