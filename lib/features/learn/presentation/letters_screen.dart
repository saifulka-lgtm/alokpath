import 'package:flutter/material.dart';

import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/l10n/learn_strings.dart';

class LettersScreen extends StatelessWidget {
  const LettersScreen({super.key});

  void _show(BuildContext context, ArabicLetter letter) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => _LetterSheet(letter: letter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(LearnStrings.lettersTitle)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(LearnStrings.lettersHint, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemCount: kArabicLetters.length,
              itemBuilder: (BuildContext context, int i) {
                final ArabicLetter l = kArabicLetters[i];
                return Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _show(context, l),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            l.char,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(fontSize: 34, height: 1.6),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.nameBn,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterSheet extends StatelessWidget {
  const _LetterSheet({required this.letter});

  final ArabicLetter letter;

  Widget _row(ThemeData theme, String label, String form) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          Text(
            form,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontSize: 38, height: 1.6),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              letter.char,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 72, height: 1.5),
            ),
            Text(
              letter.nameBn,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _row(theme, LearnStrings.formIsolated, letter.isolated),
            if (letter.joinsNext) ...<Widget>[
              _row(theme, LearnStrings.formInitial, letter.initial),
              _row(theme, LearnStrings.formMedial, letter.medial),
            ],
            _row(theme, LearnStrings.formFinal, letter.finalForm),
            if (!letter.joinsNext) ...<Widget>[
              const SizedBox(height: 8),
              Text(LearnStrings.noJoinNote, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}