import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/features/learn/domain/harakat.dart';
import 'package:alokpath/features/learn/domain/lesson.dart';
import 'package:alokpath/features/learn/domain/lesson_quiz.dart';
import 'package:alokpath/features/learn/domain/quiz.dart';
import 'package:alokpath/features/learn/presentation/quiz_screen.dart';
import 'package:alokpath/l10n/learn_path_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';

/// একটি পাঠ: হরফ/হরকত দেখা ও অনুশীলন করা।
class LessonScreen extends StatefulWidget {
  /// [questionBuilder] টেস্টে নির্দিষ্ট প্রশ্ন দিতে; না দিলে এলোমেলো প্রশ্ন বানানো হয়।
  const LessonScreen({super.key, required this.lesson, this.questionBuilder});

  final Lesson lesson;
  final List<QuizQuestion> Function(Lesson lesson)? questionBuilder;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final AppServices _services;
  bool _completed = false;
  Future<void>? _pending;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _reload();
  }

  Future<void> _reload() async {
    final Set<String> done = await _services.lessonProgress.loadCompleted();
    if (!mounted) return;
    setState(() => _completed = done.contains(widget.lesson.id));
  }

  void _finished(int score, int total) {
    if (isPassing(score, total)) {
      _pending = _services.lessonProgress.markCompleted(widget.lesson.id);
    }
  }

  Future<void> _practice() async {
    final List<QuizQuestion> questions = widget.questionBuilder != null
        ? widget.questionBuilder!(widget.lesson)
        : buildLessonQuiz(widget.lesson);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => QuizScreen(
          questions: questions,
          recordResult: false,
          onFinished: _finished,
        ),
      ),
    );
    await _pending;
    if (!mounted) return;
    await _reload();
  }

  Widget _letterCard(ThemeData theme, ArabicLetter l) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 80,
              child: Text(
                l.char,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 52, height: 1.5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(l.nameBn, style: theme.textTheme.titleMedium)),
          ],
        ),
      ),
    );
  }

  Widget _markCard(ThemeData theme, Harakah h) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 80,
              child: Text(
                h.sample,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 44, height: 1.6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(h.nameBn, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(h.shapeBn, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 2),
                  Text(h.soundBn, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Lesson lesson = widget.lesson;

    return Scaffold(
      appBar: AppBar(title: Text(lesson.titleBn)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                LearnStrings.reviewBanner,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (lesson.kind == LessonKind.letters)
            for (final ArabicLetter l in lessonLetters(lesson)) _letterCard(theme, l)
          else
            for (final Harakah h in lessonMarks(lesson)) _markCard(theme, h),
          const SizedBox(height: 12),
          if (_completed)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.check_circle, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(LearnPathStrings.completed, style: theme.textTheme.titleMedium),
              ],
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _practice,
            child: const Text(LearnPathStrings.practice),
          ),
        ],
      ),
    );
  }
}