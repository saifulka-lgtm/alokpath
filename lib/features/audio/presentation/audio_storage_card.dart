import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/l10n/audio_strings.dart';

/// সেটিংসে "অডিও সংরক্ষণ": জমা অডিওর আকার দেখায় ও মুছতে দেয়।
/// অডিও চালানোর ব্যবস্থা না থাকলে কিছু দেখায় না।
class AudioStorageCard extends StatefulWidget {
  const AudioStorageCard({super.key});

  @override
  State<AudioStorageCard> createState() => _AudioStorageCardState();
}

class _AudioStorageCardState extends State<AudioStorageCard> {
  late final AppServices _services;
  int? _bytes;
  bool _wifiOnly = true;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _refresh();
    _loadWifiOnly();
  }

  Future<void> _loadWifiOnly() async {
    final bool v = await _services.audioDownloader.loadWifiOnly();
    if (!mounted) return;
    setState(() => _wifiOnly = v);
  }

  Future<void> _setWifiOnly(bool v) async {
    setState(() => _wifiOnly = v);
    await _services.audioDownloader.saveWifiOnly(v);
  }

  Future<void> _refresh() async {
    final int b = await _services.audioCache.sizeBytes();
    if (!mounted) return;
    setState(() => _bytes = b);
  }

  Future<void> _clear() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(AudioStrings.clearTitle),
          content: const Text(AudioStrings.clearBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AudioStrings.no),
            ),
            FilledButton(
              key: const Key('audio-clear-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AudioStrings.confirmClear),
            ),
          ],
        );
      },
    );
    if (ok != true) return;

    _services.audioDownloader.cancel();
    await _services.audioCache.clear();
    if (!mounted) return;
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AudioStrings.cleared)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_services.audio.available) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    final int? bytes = _bytes;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AudioStrings.storageTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (bytes != null)
                Text(AudioStrings.storageSize(bytes), style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
              Text(AudioStrings.storageNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              SwitchListTile(
                key: const Key('audio-wifi-only'),
                contentPadding: EdgeInsets.zero,
                title: const Text(AudioStrings.wifiOnlyTitle),
                subtitle: const Text(AudioStrings.wifiOnlyNote),
                value: _wifiOnly,
                onChanged: _setWifiOnly,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.tonal(
                    key: const Key('audio-clear'),
                    onPressed: _clear,
                    child: const Text(AudioStrings.clear),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}