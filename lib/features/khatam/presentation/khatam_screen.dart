import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/khatam/domain/juz_starts.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/khatam_read_strings.dart';
import 'package:alokpath/l10n/khatam_strings.dart';

/// কুরআন খতম পরিকল্পনা: কত দিনে শেষ করবেন, কত পারা পড়া হলো।
class KhatamScreen extends StatefulWidget {
  const KhatamScreen({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<KhatamScreen> createState() => _KhatamScreenState();
}

class _KhatamScreenState extends State<KhatamScreen> {
  KhatamPlan? _plan;
  bool _started = false;

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load(AppScope.of(context).khatam);
  }

  Future<void> _load(KhatamStore store) async {
    final KhatamPlan? loaded = await store.load();
    if (!mounted) return;
    setState(() => _plan = loaded);
  }

  Future<void> _start(int days) async {
    final KhatamStore store = AppScope.of(context).khatam;
    final KhatamPlan plan = KhatamPlan(startKey: dateKey(_now), days: days);
    await store.save(plan);
    if (!mounted) return;
    setState(() => _plan = plan);
  }

  Future<void> _change(int delta) async {
    final KhatamPlan? current = _plan;
    if (current == null) return;
    final KhatamStore store = AppScope.of(context).khatam;
    final KhatamPlan next = current.withDone(current.juzDone + delta);
    await store.save(next);
    if (!mounted) return;
    setState(() => _plan = next);
  }

  /// [juz] নম্বর পারার শুরুর আয়াতে কুরআন খোলে।
  Future<void> _openJuz(int juz) async {
    final String? key = juzStartKey(juz);
    if (key == null) return;
    final AppServices services = AppScope.of(context);

    List<Chapter> chapters;
    try {
      chapters = await services.quranSource.chapters();
    } catch (_) {
      chapters = const <Chapter>[];
    }
    if (!mounted) return;

    final int surah = surahOfKey(key);
    Chapter? target;
    for (final Chapter c in chapters) {
      if (c.number == surah) {
        target = c;
        break;
      }
    }

    if (target == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(KhatamReadStrings.unavailable)),
      );
      return;
    }

    final Chapter chapter = target;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(chapter: chapter, focusVerseKey: key),
      ),
    );
  }

  Future<void> _restart() async {
    final KhatamStore store = AppScope.of(context).khatam;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text(KhatamStrings.confirmTitle),
        content: const Text(KhatamStrings.confirmBody),
        actions: <Widget>[
          TextButton(
            key: const Key('khatam-reset-no'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(KhatamStrings.no),
          ),
          TextButton(
            key: const Key('khatam-reset-yes'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(KhatamStrings.yes),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await store.clear();
    if (!mounted) return;
    setState(() => _plan = null);
  }

  String _pace(int days) {
    if (days == 30) return KhatamStrings.paceDaily();
    return KhatamStrings.paceEvery(toBnDigits('${(days / 30).round()}'));
  }

  Widget _picker(TextTheme text) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(KhatamStrings.intro, style: text.bodyMedium),
        const SizedBox(height: 16),
        Text(KhatamStrings.pick, style: text.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final int d in KhatamPlan.dayOptions)
              OutlinedButton(
                key: Key('khatam-days-$d'),
                onPressed: () => _start(d),
                child: Text(KhatamStrings.option(toBnDigits('$d'))),
              ),
          ],
        ),
      ],
    );
  }

  Widget _status(KhatamPlan plan, TextTheme text) {
    final DateTime now = _now;
    final String line;
    if (plan.finished) {
      line = KhatamStrings.finished;
    } else if (plan.isPastEnd(now)) {
      line = KhatamStrings.pastEnd;
    } else {
      final int target = plan.targetByToday(now);
      final int gap = target - plan.juzDone;
      line = gap > 0
          ? KhatamStrings.behind(toBnDigits('$target'), toBnDigits('$gap'))
          : KhatamStrings.onTrack;
    }
    return Text(line, key: const Key('khatam-status'), style: text.bodyLarge);
  }

  Widget _readNext(KhatamPlan plan, TextTheme text) {
    final int next = plan.juzDone + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('khatam-read'),
          onPressed: () => _openJuz(next),
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(KhatamReadStrings.readNext(toBnDigits('$next'))),
        ),
        const SizedBox(height: 4),
        Text(KhatamReadStrings.hint, style: text.bodySmall),
      ],
    );
  }

  Widget _tracker(KhatamPlan plan, TextTheme text) {
    final DateTime now = _now;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          KhatamStrings.dayLine(
            toBnDigits('${plan.dayNumber(now)}'),
            toBnDigits('${plan.days}'),
          ),
          key: const Key('khatam-day'),
          style: text.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(_pace(plan.days), style: text.bodyMedium),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          key: const Key('khatam-progress'),
          value: plan.juzDone / KhatamPlan.totalJuz,
          minHeight: 10,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            IconButton.filledTonal(
              key: const Key('khatam-minus'),
              tooltip: KhatamStrings.minus,
              onPressed: plan.juzDone > 0 ? () => _change(-1) : null,
              icon: const Icon(Icons.remove),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Text(
                KhatamStrings.doneLine(toBnDigits('${plan.juzDone}')),
                key: const Key('khatam-done'),
                style: text.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 16),
            IconButton.filledTonal(
              key: const Key('khatam-plus'),
              tooltip: KhatamStrings.plus,
              onPressed: plan.finished ? null : () => _change(1),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _status(plan, text),
        if (!plan.finished) ...<Widget>[
          const SizedBox(height: 16),
          _readNext(plan, text),
        ],
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const Key('khatam-restart'),
            onPressed: _restart,
            child: const Text(KhatamStrings.restart),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final KhatamPlan? plan = _plan;
    return Scaffold(
      appBar: AppBar(title: const Text(KhatamStrings.title)),
      body: plan == null ? _picker(text) : _tracker(plan, text),
    );
  }
}