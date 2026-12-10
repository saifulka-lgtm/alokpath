import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/learn/domain/learn_progress.dart';
import 'package:alokpath/features/learn/presentation/harakat_screen.dart';
import 'package:alokpath/features/learn/presentation/learn_path_screen.dart';
import 'package:alokpath/features/learn/presentation/letters_screen.dart';
import 'package:alokpath/features/learn/presentation/quiz_screen.dart';
import 'package:alokpath/features/learn/presentation/short_surahs_screen.dart';
import 'package:alokpath/l10n/learn_path_strings.dart';
import 'package:alokpath/l10n/learn_progress_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';
import 'package:alokpath/l10n/short_surah_strings.dart';

class LearnHomeScreen extends StatefulWidget {
  const LearnHomeScreen({super.key});

  @override
  State<LearnHomeScreen> createState() => _LearnHomeScreenState();
}

class _LearnHomeScreenState extends State<LearnHomeScreen> {
  QuizRecord? _record;

  @override
  void initState() {
    super.initState();
    _loadRecord();
  }

  LearnProgressStore? get _store =>
      context.getInheritedWidgetOfExactType<AppScope>()?.services.learnProgress;

  Future<void> _loadRecord() async {
    final LearnProgressStore? store = _store;
    if (store == null) return;
    final QuizRecord record = await store.load();
    if (!mounted) return;
    setState(() => _record = record);
  }

  Future<void> _go(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext context) => screen),
    );
    if (!mounted) return;
    await _loadRecord();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final QuizRecord? record = _record;

    return Scaffold(
      appBar: AppBar(title: const Text(LearnStrings.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                LearnStrings.reviewBanner,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(LearnStrings.audioNote, style: theme.textTheme.bodySmall),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.route),
              title: const Text(LearnPathStrings.cardTitle),
              subtitle: const Text(LearnPathStrings.cardSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _go(const LearnPathScreen()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text(ShortSurahStrings.cardTitle),
              subtitle: const Text(ShortSurahStrings.cardSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _go(const ShortSurahsScreen()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.translate),
              title: const Text(LearnStrings.lettersTitle),
              subtitle: const Text(LearnStrings.lettersSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _go(const LettersScreen()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.format_color_text),
              title: const Text(LearnStrings.harakatTitle),
              subtitle: const Text(LearnStrings.harakatSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _go(const HarakatScreen()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.quiz_outlined),
              title: const Text(LearnStrings.quizTitle),
              subtitle: const Text(LearnStrings.quizSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _go(const QuizScreen()),
            ),
          ),
          if (record != null && record.hasBest)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text(
                LearnProgressStrings.best(
                  toBnDigits('${record.bestScore}'),
                  toBnDigits('${record.bestTotal}'),
                  toBnDigits('${record.attempts}'),
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }
}