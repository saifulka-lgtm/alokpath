import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';
import 'package:alokpath/l10n/tasbih_strings.dart';

/// তাসবিহ গণক: বড় বোতামে ট্যাপ করলেই সংখ্যা বাড়ে।
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  TasbihState _s = const TasbihState();
  bool _started = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load(AppScope.of(context).tasbih);
  }

  Future<void> _load(TasbihStore store) async {
    final TasbihState loaded = await store.load();
    if (!mounted) return;
    setState(() {
      _s = loaded;
      _loaded = true;
    });
  }

  Future<void> _buzz(bool strong) async {
    try {
      if (strong) {
        await HapticFeedback.heavyImpact();
      } else {
        await HapticFeedback.lightImpact();
      }
    } catch (_) {
      // কম্পন না চললেও গণনা চলবে।
    }
  }

  Future<void> _tap() async {
    final TasbihStore store = AppScope.of(context).tasbih;
    final TasbihState next = _s.tapped();
    setState(() => _s = next);
    _buzz(next.hasTarget && next.count == next.target);
    await store.save(next);
  }

  Future<void> _reset() async {
    final TasbihStore store = AppScope.of(context).tasbih;
    final TasbihState next = _s.reset();
    setState(() => _s = next);
    await store.save(next);
  }

  Future<void> _setTarget(int value) async {
    final TasbihStore store = AppScope.of(context).tasbih;
    final TasbihState next = _s.withTarget(value);
    setState(() => _s = next);
    await store.save(next);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(TasbihStrings.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(TasbihStrings.targetTitle, style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final int t in TasbihState.targetOptions)
                ChoiceChip(
                  key: Key('tasbih-target-$t'),
                  label: Text(
                    t == 0 ? TasbihStrings.noTarget : toBnDigits('$t'),
                  ),
                  selected: _s.target == t,
                  onSelected: (_) => _setTarget(t),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            TasbihStrings.hint,
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          Center(
            child: Material(
              color: scheme.primaryContainer,
              shape: const CircleBorder(),
              child: InkWell(
                key: const Key('tasbih-tap'),
                customBorder: const CircleBorder(),
                onTap: _loaded ? _tap : null,
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: Center(
                    child: Text(
                      toBnDigits('${_s.count}'),
                      key: const Key('tasbih-count'),
                      style: text.displayLarge,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_s.hasTarget) LinearProgressIndicator(value: _s.progress),
          if (_s.completed) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              TasbihStrings.done,
              key: const Key('tasbih-done'),
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton.icon(
              key: const Key('tasbih-reset'),
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text(TasbihStrings.reset),
            ),
          ),
          const SizedBox(height: 24),
          Text(TasbihStrings.note, style: text.bodySmall),
        ],
      ),
    );
  }
}