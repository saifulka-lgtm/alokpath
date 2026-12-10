import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/learn/domain/lesson.dart';
import 'package:alokpath/features/learn/presentation/lesson_screen.dart';
import 'package:alokpath/l10n/learn_path_strings.dart';

/// ধাপে ধাপে পাঠের তালিকা ও অগ্রগতি।
class LearnPathScreen extends StatefulWidget {
  const LearnPathScreen({super.key});

  @override
  State<LearnPathScreen> createState() => _LearnPathScreenState();
}

class _LearnPathScreenState extends State<LearnPathScreen> {
  late final AppServices _services;
  Set<String> _done = <String>{};

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _reload();
  }

  Future<void> _reload() async {
    final Set<String> done = await _services.lessonProgress.loadCompleted();
    if (!mounted) return;
    setState(() => _done = done);
  }

  Future<void> _open(Lesson lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => LessonScreen(lesson: lesson),
      ),
    );
    if (!mounted) return;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int doneCount =
        kLessons.where((Lesson l) => _done.contains(l.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text(LearnPathStrings.cardTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            LearnPathStrings.intro(toBnDigits('$kPassPercent')),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(LearnPathStrings.methodNote, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Text(
            LearnPathStrings.progress(
              toBnDigits('$doneCount'),
              toBnDigits('${kLessons.length}'),
            ),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          for (final Lesson l in kLessons)
            Card(
              child: ListTile(
                leading: Icon(
                  _done.contains(l.id)
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: _done.contains(l.id) ? theme.colorScheme.primary : null,
                ),
                title: Text(l.titleBn),
                subtitle: Text(lessonSummaryBn(l)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(l),
              ),
            ),
        ],
      ),
    );
  }
}