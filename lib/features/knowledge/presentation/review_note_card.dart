import 'package:flutter/material.dart';

import 'package:alokpath/features/knowledge/data/shared_prefs_review_note_store.dart';
import 'package:alokpath/features/knowledge/domain/review_note.dart';
import 'package:alokpath/l10n/review_strings.dart';

/// প্রতিটি দোয়ার নিচে পর্যালোচকের "ঠিক আছে / সংশোধন দরকার" ও নোট।
class ReviewNoteCard extends StatefulWidget {
  const ReviewNoteCard({super.key, required this.entryId, this.store});

  final String entryId;

  /// টেস্টে নকল ভাণ্ডার দিতে; না দিলে ফোনের ভাণ্ডার।
  final ReviewNoteStore? store;

  @override
  State<ReviewNoteCard> createState() => _ReviewNoteCardState();
}

class _ReviewNoteCardState extends State<ReviewNoteCard> {
  late final ReviewNoteStore _store;
  final TextEditingController _controller = TextEditingController();
  ReviewVerdict? _verdict;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? SharedPrefsReviewNoteStore();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final Map<String, ReviewNote> all = await _store.loadAll();
    final ReviewNote? n = all[widget.entryId];
    if (!mounted) return;
    setState(() {
      _verdict = n?.verdict;
      _controller.text = n?.text ?? '';
      _loaded = true;
    });
  }

  Future<void> _persist() async {
    final String text = _controller.text;
    if (_verdict == null && text.trim().isEmpty) {
      await _store.save(widget.entryId, null);
    } else {
      await _store.save(
        widget.entryId,
        ReviewNote(verdict: _verdict ?? ReviewVerdict.fix, text: text),
      );
    }
  }

  void _pick(ReviewVerdict v, bool selected) {
    setState(() => _verdict = selected ? v : null);
    _persist();
  }

  void _onText(String value) {
    if (_verdict == null && value.trim().isNotEmpty) {
      setState(() => _verdict = ReviewVerdict.fix);
    }
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (!_loaded) return const SizedBox.shrink();
    return Card(
      key: const Key('review-note-card'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(ReviewStrings.cardTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                ChoiceChip(
                  label: const Text(ReviewStrings.okLabel),
                  selected: _verdict == ReviewVerdict.ok,
                  onSelected: (bool s) => _pick(ReviewVerdict.ok, s),
                ),
                ChoiceChip(
                  label: const Text(ReviewStrings.fixLabel),
                  selected: _verdict == ReviewVerdict.fix,
                  onSelected: (bool s) => _pick(ReviewVerdict.fix, s),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              onChanged: _onText,
              decoration: const InputDecoration(
                hintText: ReviewStrings.noteHint,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}