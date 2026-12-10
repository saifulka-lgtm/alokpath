import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/path/domain/path_models.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/l10n/path_strings.dart';

/// ভাবনার খাতা: নিজের লেখা, শুধু ফোনে থাকে।
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, this.prompt, this.now});

  /// সাপ্তাহিক প্রশ্ন থেকে এলে সেটি লেখার ওপরে দেখায়।
  final String? prompt;

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _input = TextEditingController();
  List<JournalEntry> _entries = <JournalEntry>[];
  bool _started = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reload(AppScope.of(context).journal);
  }

  Future<void> _reload(JournalStore store) async {
    final List<JournalEntry> list = await store.all();
    if (!mounted) return;
    setState(() => _entries = list);
  }

  Future<void> _save() async {
    final String text = _input.text.trim();
    if (text.isEmpty) return;
    final JournalStore store = AppScope.of(context).journal;
    final DateTime now = (widget.now ?? DateTime.now)();
    final String id =
        '${DateTime.now().microsecondsSinceEpoch}-${_entries.length}';
    await store.add(JournalEntry(id: id, dateKey: dateKey(now), text: text));
    _input.clear();
    await _reload(store);
  }

  Future<void> _delete(String id) async {
    final JournalStore store = AppScope.of(context).journal;
    await store.remove(id);
    await _reload(store);
  }

  String _dateLabel(String key) {
    final List<String> p = key.split('-');
    if (p.length != 3) return key;
    return toBnDigits('${int.tryParse(p[2]) ?? 0}/${int.tryParse(p[1]) ?? 0}/${p[0]}');
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(PathStrings.journalTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(PathStrings.journalPrivate, style: text.bodySmall),
          const SizedBox(height: 12),
          if (widget.prompt != null) ...<Widget>[
            Text(
              widget.prompt!,
              key: const Key('journal-prompt'),
              style: text.titleMedium,
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            key: const Key('journal-input'),
            controller: _input,
            maxLength: JournalEntry.maxLen,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: PathStrings.journalHint,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              key: const Key('journal-save'),
              onPressed: _save,
              child: const Text(PathStrings.journalSave),
            ),
          ),
          const SizedBox(height: 16),
          if (_entries.isEmpty)
            Text(PathStrings.journalEmpty, style: text.bodyMedium)
          else
            for (final JournalEntry e in _entries)
              Card(
                key: Key('journal-entry-${e.id}'),
                child: ListTile(
                  title: Text(e.text),
                  subtitle: Text(_dateLabel(e.dateKey)),
                  trailing: IconButton(
                    key: Key('journal-delete-${e.id}'),
                    tooltip: PathStrings.journalDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(e.id),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}