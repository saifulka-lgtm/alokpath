import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/path/domain/path_models.dart';
import 'package:alokpath/features/path/presentation/journal_screen.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/l10n/path_strings.dart';

/// আমার পথ: আজকের অভ্যাস, খতমের অবস্থা, সাপ্তাহিক ভাবনা।
class PathScreen extends StatefulWidget {
  const PathScreen({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<PathScreen> createState() => _PathScreenState();
}

class _PathScreenState extends State<PathScreen> {
  List<String> _habits = <String>[];
  Set<String> _done = <String>{};
  KhatamPlan? _khatam;
  bool _loaded = false;
  bool _started = false;
  bool _editing = false;
  final List<String> _selected = <String>[];
  final TextEditingController _custom = TextEditingController();

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load(AppScope.of(context));
  }

  Future<void> _load(AppServices s) async {
    final List<String> habits = await s.habits.loadHabits();
    final Set<String> done = await s.habits.doneOn(dateKey(_now));
    final KhatamPlan? khatam = await s.khatam.load();
    if (!mounted) return;
    setState(() {
      _habits = habits;
      _done = done;
      _khatam = khatam;
      _loaded = true;
      _editing = habits.isEmpty;
      _selected
        ..clear()
        ..addAll(habits);
    });
  }

  void _toggleOption(String option) {
    setState(() {
      if (_selected.contains(option)) {
        _selected.remove(option);
      } else if (_selected.length < maxHabits) {
        _selected.add(option);
      }
    });
  }

  void _addCustom() {
    final String t = _custom.text.trim();
    if (t.isEmpty) return;
    setState(() {
      if (!_selected.contains(t) && _selected.length < maxHabits) {
        _selected.add(t);
      }
      _custom.clear();
    });
  }

  Future<void> _saveHabits() async {
    final HabitStore store = AppScope.of(context).habits;
    final List<String> clean = sanitizeHabits(_selected);
    await store.saveHabits(clean);
    final Set<String> done = await store.doneOn(dateKey(_now));
    if (!mounted) return;
    setState(() {
      _habits = clean;
      _done = done;
      _editing = false;
    });
  }

  Future<void> _toggleHabit(String habit) async {
    final HabitStore store = AppScope.of(context).habits;
    final String key = dateKey(_now);
    await store.toggle(key, habit);
    final Set<String> fresh = await store.doneOn(key);
    if (!mounted) return;
    setState(() => _done = fresh);
  }

  void _openJournal({String? prompt}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            JournalScreen(prompt: prompt, now: widget.now),
      ),
    );
  }

  List<Widget> _pickerChildren(TextTheme text) {
    final List<String> extra = _selected
        .where((String s) => !PathStrings.presets.contains(s))
        .toList();
    return <Widget>[
      Text(PathStrings.pickTitle, style: text.titleMedium),
      const SizedBox(height: 4),
      Text(PathStrings.pickHint, style: text.bodyMedium),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (int i = 0; i < PathStrings.presets.length; i++)
            FilterChip(
              key: Key('path-preset-$i'),
              label: Text(PathStrings.presets[i]),
              selected: _selected.contains(PathStrings.presets[i]),
              onSelected: (_) => _toggleOption(PathStrings.presets[i]),
            ),
          for (int j = 0; j < extra.length; j++)
            FilterChip(
              key: Key('path-extra-$j'),
              label: Text(extra[j]),
              selected: true,
              onSelected: (_) => _toggleOption(extra[j]),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              key: const Key('path-custom'),
              controller: _custom,
              maxLength: maxHabitLen,
              decoration: const InputDecoration(
                hintText: PathStrings.customHint,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            key: const Key('path-add-custom'),
            onPressed: _addCustom,
            child: const Text(PathStrings.addCustom),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        PathStrings.selectedCount(toBnDigits('${_selected.length}')),
        key: const Key('path-selected-count'),
        style: text.bodyMedium,
      ),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          FilledButton(
            key: const Key('path-save'),
            onPressed: _selected.isEmpty ? null : _saveHabits,
            child: const Text(PathStrings.save),
          ),
          if (_habits.isNotEmpty) ...<Widget>[
            const SizedBox(width: 8),
            TextButton(
              key: const Key('path-cancel-edit'),
              onPressed: () => setState(() => _editing = false),
              child: const Text(PathStrings.cancel),
            ),
          ],
        ],
      ),
    ];
  }

  List<Widget> _todayChildren(TextTheme text) {
    final int doneCount = _habits.where(_done.contains).length;
    final String prompt =
        PathStrings.prompts[weekIndex(_now) % PathStrings.prompts.length];
    return <Widget>[
      Text(PathStrings.todayTitle, style: text.titleMedium),
      const SizedBox(height: 4),
      Text(
        PathStrings.progress(
          toBnDigits('$doneCount'),
          toBnDigits('${_habits.length}'),
        ),
        key: const Key('path-progress'),
        style: text.bodyMedium,
      ),
      for (int i = 0; i < _habits.length; i++)
        CheckboxListTile(
          key: Key('path-habit-$i'),
          value: _done.contains(_habits[i]),
          onChanged: (_) => _toggleHabit(_habits[i]),
          title: Text(_habits[i]),
          controlAffinity: ListTileControlAffinity.leading,
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: const Key('path-edit'),
          onPressed: () => setState(() {
            _selected
              ..clear()
              ..addAll(_habits);
            _editing = true;
          }),
          child: const Text(PathStrings.edit),
        ),
      ),
      if (_khatam != null) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          PathStrings.khatamLine(toBnDigits('${_khatam!.juzDone}')),
          key: const Key('path-khatam'),
          style: text.bodyLarge,
        ),
      ],
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(PathStrings.weeklyTitle, style: text.titleSmall),
              const SizedBox(height: 8),
              Text(prompt, key: const Key('path-prompt'), style: text.bodyLarge),
              const SizedBox(height: 12),
              FilledButton.tonal(
                key: const Key('path-write'),
                onPressed: () => _openJournal(prompt: prompt),
                child: const Text(PathStrings.writeAbout),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const Key('path-journal'),
        onPressed: () => _openJournal(),
        child: const Text(PathStrings.openJournal),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(PathStrings.title)),
      body: !_loaded
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(PathStrings.intro, style: text.bodyMedium),
                const SizedBox(height: 16),
                ..._editing ? _pickerChildren(text) : _todayChildren(text),
              ],
            ),
    );
  }
}