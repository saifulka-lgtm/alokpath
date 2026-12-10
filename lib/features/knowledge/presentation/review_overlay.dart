import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/knowledge/data/shared_prefs_review_note_store.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/review_note.dart';
import 'package:alokpath/features/knowledge/presentation/review_report_screen.dart';
import 'package:alokpath/l10n/review_strings.dart';

/// প্রিভিউ-মোডে MaterialApp-এর navigatorKey হিসেবে ব্যবহার হয়,
/// যাতে ভাসমান বোতাম যেকোনো পাতার ওপরে মতামতের শিট খুলতে পারে।
final GlobalKey<NavigatorState> reviewNavigatorKey = GlobalKey<NavigatorState>();

/// প্রতিটি পাতার ওপরে ভাসমান "মতামত" বোতাম বসায় (শুধু প্রিভিউ-APK-তে)।
class ReviewOverlay extends StatelessWidget {
  const ReviewOverlay({super.key, required this.child});

  final Widget child;

  void _open() {
    final BuildContext? ctx = reviewNavigatorKey.currentContext;
    if (ctx == null) return;
    showModalBottomSheet<void>(
      context: ctx,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => const _GeneralNoteSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Stack(
      children: <Widget>[
        Positioned.fill(child: child),
        Positioned(
          right: 8,
          bottom: 110,
          child: Material(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(20),
            elevation: 3,
            child: InkWell(
              key: const Key('review-fab'),
              borderRadius: BorderRadius.circular(20),
              onTap: _open,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.rate_review_outlined,
                        size: 18, color: scheme.onTertiaryContainer),
                    const SizedBox(width: 6),
                    Text(
                      ReviewStrings.fabLabel,
                      style: TextStyle(
                        color: scheme.onTertiaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GeneralNoteSheet extends StatefulWidget {
  const _GeneralNoteSheet();

  @override
  State<_GeneralNoteSheet> createState() => _GeneralNoteSheetState();
}

class _GeneralNoteSheetState extends State<_GeneralNoteSheet> {
  final TextEditingController _place = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String note = _note.text.trim();
    if (note.isEmpty) return;
    final String place = _place.text.trim();
    final String text = place.isEmpty ? note : '[$place] $note';
    await SharedPrefsReviewNoteStore().save(
      'general-${DateTime.now().millisecondsSinceEpoch}',
      ReviewNote(verdict: ReviewVerdict.fix, text: text),
    );
    if (!mounted) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text(ReviewStrings.saved)));
  }

  Future<void> _sendAll() async {
    final BuildContext? navContext = reviewNavigatorKey.currentContext;
    if (navContext == null) return;
    final AppServices services = AppScope.of(navContext);
    final List<KnowledgeEntry> all = await services.knowledge.load();
    final List<KnowledgeEntry> adhkar = all
        .where((KnowledgeEntry e) => e.category == KnowledgeCategory.adhkar)
        .toList();
    if (!mounted) return;
    Navigator.of(context).pop();
    reviewNavigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ReviewReportScreen(entries: adhkar),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      key: const Key('review-sheet'),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(ReviewStrings.sheetTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            key: const Key('review-place-field'),
            controller: _place,
            decoration: const InputDecoration(
              hintText: ReviewStrings.placeHint,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('review-note-field'),
            controller: _note,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: ReviewStrings.generalHint,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('review-save'),
            onPressed: _save,
            child: const Text(ReviewStrings.save),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('review-send-all'),
            onPressed: _sendAll,
            child: const Text(ReviewStrings.sendAll),
          ),
        ],
      ),
    );
  }
}