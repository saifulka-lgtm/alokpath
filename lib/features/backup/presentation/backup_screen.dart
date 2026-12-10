import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/backup/domain/backup_data.dart';
import 'package:alokpath/features/backup/domain/backup_service.dart';
import 'package:alokpath/l10n/backup_strings.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final TextEditingController _out = TextEditingController();
  final TextEditingController _in = TextEditingController();
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _out.dispose();
    _in.dispose();
    super.dispose();
  }

  Future<void> _make() async {
    final BackupService service = BackupService(AppScope.of(context));
    final BackupData data = await service.collect();
    if (!mounted) return;
    setState(() => _out.text = data.encode());
  }

  Future<void> _copy() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _out.text));
    messenger.showSnackBar(const SnackBar(content: Text(BackupStrings.copied)));
  }

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null) return;
    setState(() => _in.text = data!.text!);
  }

  Future<void> _restore() async {
    final BackupService service = BackupService(AppScope.of(context));
    if (_in.text.trim().isEmpty) {
      setState(() {
        _message = BackupStrings.emptyInput;
        _messageIsError = true;
      });
      return;
    }
    try {
      final BackupData data = BackupData.decode(_in.text);
      final BackupRestoreResult r = await service.restore(data);
      if (!mounted) return;
      setState(() {
        _message = BackupStrings.restored(
          r.bookmarksAdded,
          r.memorizedAdded,
          r.lessonsAdded,
        );
        _messageIsError = false;
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _message = e.message;
        _messageIsError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(BackupStrings.title)),
      body: ListView(
        padding: screenPadding(context),
        children: <Widget>[
          const Text(BackupStrings.intro),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(BackupStrings.makeTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text(BackupStrings.makeHint),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('backup-make'),
                    onPressed: _make,
                    child: const Text(BackupStrings.makeButton),
                  ),
                  if (_out.text.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('backup-text'),
                      controller: _out,
                      readOnly: true,
                      maxLines: 4,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      key: const Key('backup-copy'),
                      onPressed: _copy,
                      child: const Text(BackupStrings.copyButton),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(BackupStrings.restoreTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('restore-input'),
                    controller: _in,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: BackupStrings.restoreHint,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton(
                        onPressed: _paste,
                        child: const Text(BackupStrings.pasteButton),
                      ),
                      FilledButton(
                        key: const Key('restore-run'),
                        onPressed: _restore,
                        child: const Text(BackupStrings.restoreButton),
                      ),
                    ],
                  ),
                  if (_message != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      toBnDigits(_message!),
                      key: const Key('backup-msg'),
                      style: TextStyle(
                        color: _messageIsError
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(BackupStrings.restoreNote, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(BackupStrings.privacyNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}