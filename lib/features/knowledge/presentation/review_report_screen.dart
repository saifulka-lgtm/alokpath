import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/knowledge/data/shared_prefs_review_note_store.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/review_note.dart';
import 'package:alokpath/l10n/review_strings.dart';

/// সব মতামতের রিপোর্ট দেখায়; কপি বা হোয়াটসঅ্যাপে পাঠানোর বোতাম আছে।
class ReviewReportScreen extends StatefulWidget {
  const ReviewReportScreen({super.key, required this.entries, this.store});

  final List<KnowledgeEntry> entries;
  final ReviewNoteStore? store;

  @override
  State<ReviewReportScreen> createState() => _ReviewReportScreenState();
}

class _ReviewReportScreenState extends State<ReviewReportScreen> {
  String? _report;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ReviewNoteStore store = widget.store ?? SharedPrefsReviewNoteStore();
    final Map<String, ReviewNote> notes = await store.loadAll();
    final String date = DateTime.now().toIso8601String().substring(0, 10);
    final String text = buildReviewReport(widget.entries, notes, date: date);
    if (!mounted) return;
    setState(() => _report = text);
  }

  Future<void> _copy() async {
    final String? r = _report;
    if (r == null) return;
    await Clipboard.setData(ClipboardData(text: r));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(ReviewStrings.copied)));
  }

  Future<void> _whatsapp() async {
    await _copy();
    try {
      final bool ok = await launchUrl(
        Uri.parse('https://wa.me/${ReviewStrings.reportPhone}'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) _failed();
    } catch (_) {
      if (mounted) _failed();
    }
  }

  void _failed() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(ReviewStrings.whatsappFailed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? report = _report;
    return Scaffold(
      appBar: AppBar(title: const Text(ReviewStrings.reportTitle)),
      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: screenPadding(context),
              children: <Widget>[
                Text(ReviewStrings.reportHelp, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('review-copy'),
                  onPressed: _copy,
                  icon: const Icon(Icons.copy),
                  label: const Text(ReviewStrings.copy),
                ),
                if (ReviewStrings.reportPhone.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    key: const Key('review-whatsapp'),
                    onPressed: _whatsapp,
                    icon: const Icon(Icons.send),
                    label: const Text(ReviewStrings.openWhatsapp),
                  ),
                ],
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SelectableText(report),
                  ),
                ),
              ],
            ),
    );
  }
}