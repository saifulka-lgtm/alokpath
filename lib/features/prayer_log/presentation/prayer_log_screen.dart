import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/l10n/prayer_log_strings.dart';

/// নামাজের হিসাব: আজ ও গত ৬ দিনের পাঁচ ওয়াক্ত টিক দিয়ে রাখা।
class PrayerLogScreen extends StatefulWidget {
  const PrayerLogScreen({super.key, this.now});

  /// টেস্টে নির্দিষ্ট তারিখ দেওয়ার জন্য।
  final DateTime Function()? now;

  @override
  State<PrayerLogScreen> createState() => _PrayerLogScreenState();
}

class _PrayerLogScreenState extends State<PrayerLogScreen> {
  late final List<DateTime> _days;
  final Map<String, Set<Salah>> _done = <String, Set<Salah>>{};
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _days = lastDays((widget.now ?? DateTime.now)(), 7);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load(AppScope.of(context).prayerLog);
  }

  Future<void> _load(PrayerLogStore store) async {
    final Map<String, Set<Salah>> loaded = <String, Set<Salah>>{};
    for (final DateTime d in _days) {
      final String k = dateKey(d);
      loaded[k] = await store.load(k);
    }
    if (!mounted) return;
    setState(() {
      _done
        ..clear()
        ..addAll(loaded);
    });
  }

  Future<void> _toggle(String key, Salah salah) async {
    final PrayerLogStore store = AppScope.of(context).prayerLog;
    await store.toggle(key, salah);
    final Set<Salah> fresh = await store.load(key);
    if (!mounted) return;
    setState(() => _done[key] = fresh);
  }

  String _dayTitle(int i, DateTime d) {
    if (i == 0) return PrayerLogStrings.today;
    if (i == 1) return PrayerLogStrings.yesterday;
    return toBnDigits('${d.day}/${d.month}');
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    int total = 0;
    for (final Set<Salah> s in _done.values) {
      total += s.length;
    }
    return Scaffold(
      appBar: AppBar(title: const Text(PrayerLogStrings.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(PrayerLogStrings.intro, style: text.bodyMedium),
          const SizedBox(height: 12),
          Text(
            '${PrayerLogStrings.weekTotal}: ${toBnDigits('$total/35')}',
            key: const Key('salah-total'),
            style: text.titleMedium,
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < _days.length; i++) _dayCard(i, _days[i]),
        ],
      ),
    );
  }

  Widget _dayCard(int i, DateTime d) {
    final String key = dateKey(d);
    final Set<Salah> set = _done[key] ?? <Salah>{};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  _dayTitle(i, d),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(toBnDigits('${set.length}/5')),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                for (final Salah s in Salah.values)
                  FilterChip(
                    key: Key('salah-$key-${s.index}'),
                    label: Text(PrayerLogStrings.names[s.index]),
                    selected: set.contains(s),
                    onSelected: (_) => _toggle(key, s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}