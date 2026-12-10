import 'dart:math';

import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/explore/domain/surah_quiz.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// সূরার নাম, ক্রম ও আয়াত সংখ্যার কুইজ। সেরা স্কোর ফোনে থাকে।
class SurahQuizScreen extends StatefulWidget {
  const SurahQuizScreen({super.key, this.random});

  /// টেস্টে নির্দিষ্ট ক্রম পেতে।
  final Random? random;

  @override
  State<SurahQuizScreen> createState() => _SurahQuizScreenState();
}

class _SurahQuizScreenState extends State<SurahQuizScreen> {
  late final AppServices _services;
  List<SurahQuestion>? _questions;
  int _index = 0;
  int _score = 0;
  int? _picked;
  int _best = 0;
  bool _newBest = false;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _load();
  }

  Future<void> _load() async {
    List<Chapter> chapters = const <Chapter>[];
    try {
      chapters = await _services.quranSource.chapters();
    } catch (_) {
      // কুরআন-ডেটা না পেলে শুধু নাম ও ক্রমের প্রশ্ন হবে।
    }
    final int best = await _services.quiz.best();
    if (!mounted) return;
    setState(() {
      _questions = buildSurahQuiz(
        chapters: chapters,
        random: widget.random ?? Random(),
      );
      _index = 0;
      _score = 0;
      _picked = null;
      _best = best;
      _newBest = false;
    });
  }

  void _pick(int i, SurahQuestion q) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (i == q.correctIndex) _score++;
    });
  }

  Future<void> _next(int total) async {
    final bool finished = _index + 1 >= total;
    setState(() {
      _index++;
      _picked = null;
    });
    if (finished) await _finish();
  }

  /// খেলা শেষে স্কোর আগের সেরার চেয়ে বেশি হলে রাখে।
  Future<void> _finish() async {
    if (_score <= _best) return;
    final int score = _score;
    await _services.quiz.saveBest(score);
    if (!mounted) return;
    setState(() {
      _best = score;
      _newBest = true;
    });
  }

  void _restart() {
    setState(() => _questions = null);
    _load();
  }

  IconData _iconFor(int i, SurahQuestion q) {
    final int? picked = _picked;
    if (picked == null) return Icons.radio_button_unchecked;
    if (i == q.correctIndex) return Icons.check_circle;
    if (i == picked) return Icons.cancel;
    return Icons.radio_button_unchecked;
  }

  Color? _colorFor(int i, SurahQuestion q, ColorScheme scheme) {
    final int? picked = _picked;
    if (picked == null) return null;
    if (i == q.correctIndex) return scheme.primary;
    if (i == picked) return scheme.error;
    return null;
  }

  Widget _questionView(BuildContext context, SurahQuestion q, int total) {
    final ThemeData theme = Theme.of(context);
    final int? picked = _picked;
    final bool isLast = _index == total - 1;

    return ListView(
      padding: screenPadding(context),
      children: <Widget>[
        Text(
          ExploreStrings.progress(_index + 1, total),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              q.prompt,
              key: const Key('quiz-prompt'),
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        for (int i = 0; i < q.options.length; i++)
          Card(
            child: ListTile(
              key: Key('quiz-option-$i'),
              leading: Icon(
                _iconFor(i, q),
                color: _colorFor(i, q, theme.colorScheme),
              ),
              title: Text(q.options[i]),
              onTap: () => _pick(i, q),
            ),
          ),
        if (picked != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            picked == q.correctIndex
                ? ExploreStrings.correct
                : ExploreStrings.wrong(q.options[q.correctIndex]),
            key: const Key('quiz-feedback'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('quiz-next'),
            onPressed: () => _next(total),
            child: Text(isLast ? ExploreStrings.finish : ExploreStrings.next),
          ),
        ],
      ],
    );
  }

  Widget _resultView(BuildContext context, int total) {
    final ThemeData theme = Theme.of(context);
    return ListView(
      padding: screenPadding(context),
      children: <Widget>[
        const SizedBox(height: 24),
        Text(
          ExploreStrings.score(_score, total),
          key: const Key('quiz-result'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        if (_newBest)
          Text(
            ExploreStrings.newBest,
            key: const Key('quiz-new-best'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          )
        else if (_best > 0)
          Text(
            ExploreStrings.bestScore(_best, total),
            key: const Key('quiz-best'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('quiz-restart'),
          onPressed: _restart,
          child: const Text(ExploreStrings.restart),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<SurahQuestion>? qs = _questions;
    return Scaffold(
      appBar: AppBar(title: const Text(ExploreStrings.quizTitle)),
      body: qs == null
          ? const Center(child: CircularProgressIndicator())
          : (_index >= qs.length
              ? _resultView(context, qs.length)
              : _questionView(context, qs[_index], qs.length)),
    );
  }
}