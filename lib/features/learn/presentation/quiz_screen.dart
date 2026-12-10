import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/learn/domain/learn_progress.dart';
import 'package:alokpath/features/learn/domain/quiz.dart';
import 'package:alokpath/l10n/learn_progress_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';

class QuizScreen extends StatefulWidget {
  /// [questions] না দিলে প্রতিবার নতুন করে এলোমেলো প্রশ্ন বানানো হয়।
  /// [onFinished] শেষ প্রশ্নের পর (স্কোর, মোট) নিয়ে ডাকা হয়।
  /// [recordResult] false হলে সর্বোচ্চ-স্কোরে এই ফল যোগ হয় না (পাঠের অনুশীলনে)।
  const QuizScreen({
    super.key,
    this.questions,
    this.onFinished,
    this.recordResult = true,
  });

  final List<QuizQuestion>? questions;
  final void Function(int score, int total)? onFinished;
  final bool recordResult;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _done = false;
  QuizRecord? _record;

  @override
  void initState() {
    super.initState();
    _questions = widget.questions ?? buildQuiz();
  }

  void _pick(int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (i == _questions[_index].correctIndex) _score++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      setState(() => _done = true);
      widget.onFinished?.call(_score, _questions.length);
      if (widget.recordResult) _saveResult();
    } else {
      setState(() {
        _index++;
        _picked = null;
      });
    }
  }

  /// ফল সংরক্ষণ করে। সংরক্ষণ-ব্যবস্থা না থাকলে (যেমন আলাদা পরীক্ষায়) কিছু করে না।
  Future<void> _saveResult() async {
    final LearnProgressStore? store =
        context.getInheritedWidgetOfExactType<AppScope>()?.services.learnProgress;
    if (store == null) return;
    final QuizRecord record =
        await store.recordResult(score: _score, total: _questions.length);
    if (!mounted) return;
    setState(() => _record = record);
  }

  void _again() {
    setState(() {
      _questions = widget.questions ?? buildQuiz();
      _index = 0;
      _score = 0;
      _picked = null;
      _done = false;
      _record = null;
    });
  }

  Widget _result(ThemeData theme) {
    final QuizRecord? record = _record;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              LearnStrings.score(
                toBnDigits('$_score'),
                toBnDigits('${_questions.length}'),
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            if (record != null && record.hasBest) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                LearnProgressStrings.best(
                  toBnDigits('${record.bestScore}'),
                  toBnDigits('${record.bestTotal}'),
                  toBnDigits('${record.attempts}'),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: _again, child: const Text(LearnStrings.again)),
          ],
        ),
      ),
    );
  }

  Widget _option(ColorScheme scheme, QuizQuestion q, int i) {
    final bool answered = _picked != null;
    Color? color;
    if (answered) {
      if (i == q.correctIndex) {
        color = scheme.primaryContainer;
      } else if (i == _picked) {
        color = scheme.errorContainer;
      }
    }
    return Card(
      color: color,
      child: ListTile(
        title: Text(q.options[i]),
        onTap: answered ? null : () => _pick(i),
      ),
    );
  }

  Widget _question(ThemeData theme) {
    final QuizQuestion q = _questions[_index];
    final bool answered = _picked != null;
    final bool last = _index + 1 >= _questions.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          LearnStrings.questionOf(
            toBnDigits('${_index + 1}'),
            toBnDigits('${_questions.length}'),
          ),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Text(q.prompt, style: theme.textTheme.titleMedium),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            q.glyph,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontSize: 72, height: 1.6),
          ),
        ),
        for (int i = 0; i < q.options.length; i++) _option(theme.colorScheme, q, i),
        if (answered) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            _picked == q.correctIndex
                ? LearnStrings.correct
                : '${LearnStrings.wrongPrefix} ${q.options[q.correctIndex]}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _next,
            child: Text(last ? LearnStrings.finish : LearnStrings.next),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(LearnStrings.quizTitle)),
      body: _done ? _result(theme) : _question(theme),
    );
  }
}