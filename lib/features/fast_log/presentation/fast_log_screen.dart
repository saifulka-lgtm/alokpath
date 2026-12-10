import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/fast_log/domain/fast_log.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/l10n/fast_log_strings.dart';

/// রোজার হিসাব: গত ৩০ দিনের মধ্যে কোন দিন রোজা রাখা হয়েছে তা চিহ্নিত করা।
class FastLogScreen extends StatefulWidget {
  const FastLogScreen({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<FastLogScreen> createState() => _FastLogScreenState();
}

class _FastLogScreenState extends State<FastLogScreen> {
  late final List<DateTime> _days;
  Set<String> _done = <String>{};
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _days = lastDays((widget.now ?? DateTime.now)(), 30);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load(AppScope.of(context).fastLog);
  }

  Future<void> _load(FastLogStore store) async {
    final Set<String> loaded = await store.load();
    if (!mounted) return;
    setState(() => _done = loaded);
  }

  Future<void> _toggle(String key) async {
    final FastLogStore store = AppScope.of(context).fastLog;
    await store.toggle(key);
    final Set<String> fresh = await store.load();
    if (!mounted) return;
    setState(() => _done = fresh);
  }

  String _dayTitle(int i, DateTime d) {
    if (i == 0) return FastLogStrings.today;
    if (i == 1) return FastLogStrings.yesterday;
    return toBnDigits('${d.day}/${d.month}/${d.year}');
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int recent =
        _days.where((DateTime d) => _done.contains(dateKey(d))).length;
    return Scaffold(
      appBar: AppBar(title: const Text(FastLogStrings.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(FastLogStrings.intro, style: text.bodyMedium),
          const SizedBox(height: 12),
          Text(
            '${FastLogStrings.last30}: ${toBnDigits('$recent')}',
            key: const Key('fast-recent'),
            style: text.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${FastLogStrings.total}: ${toBnDigits('${_done.length}')}',
            key: const Key('fast-total'),
            style: text.bodyMedium,
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _days.length; i++)
            CheckboxListTile(
              key: Key('fast-${dateKey(_days[i])}'),
              value: _done.contains(dateKey(_days[i])),
              onChanged: (_) => _toggle(dateKey(_days[i])),
              title: Text(_dayTitle(i, _days[i])),
              controlAffinity: ListTileControlAffinity.leading,
            ),
        ],
      ),
    );
  }
}