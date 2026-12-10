import 'package:flutter/material.dart';

import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/zakat/domain/zakat_calculator.dart';
import 'package:alokpath/l10n/zakat_strings.dart';

String _group(String intPart) {
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) b.write(',');
    b.write(intPart[i]);
  }
  return b.toString();
}

String _taka(double v) {
  final String fixed = v.toStringAsFixed(2);
  final List<String> parts = fixed.split('.');
  final String frac = parts[1] == '00' ? '' : '.${parts[1]}';
  return '${toBnDigits('${_group(parts[0])}$frac')} টাকা';
}

/// যাকাত ক্যালকুলেটর। ফিচার-ফ্ল্যাগ বন্ধ থাকলে "আরও" তালিকায় আসে না।
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key, this.config = const ZakatConfig()});

  final ZakatConfig config;

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final Map<String, TextEditingController> _c = <String, TextEditingController>{
    for (final String k in <String>[
      'cash',
      'goldGrams',
      'silverGrams',
      'goldPrice',
      'silverPrice',
      'goods',
      'receivables',
      'debts',
    ])
      k: TextEditingController(),
  };

  NisabBasis _basis = NisabBasis.silver;
  ZakatResult? _result;
  bool _badInput = false;

  @override
  void dispose() {
    for (final TextEditingController c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _calculate() {
    final Map<String, double?> v = <String, double?>{
      for (final MapEntry<String, TextEditingController> e in _c.entries)
        e.key: parseAmount(e.value.text),
    };
    if (v.values.any((double? x) => x == null)) {
      setState(() {
        _badInput = true;
        _result = null;
      });
      return;
    }
    final ZakatInput input = ZakatInput(
      cash: v['cash']!,
      goldGrams: v['goldGrams']!,
      silverGrams: v['silverGrams']!,
      goldPricePerGram: v['goldPrice']!,
      silverPricePerGram: v['silverPrice']!,
      businessGoods: v['goods']!,
      receivables: v['receivables']!,
      debts: v['debts']!,
    );
    setState(() {
      _badInput = false;
      _result = calculateZakat(input, basis: _basis, config: widget.config);
    });
  }

  Widget _field(String id, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: Key('zakat-$id'),
        controller: _c[id],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final TextStyle? style = bold
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(value, style: style),
        ],
      ),
    );
  }

  Widget _resultCard(ZakatResult r) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Widget> children = <Widget>[
      Text(ZakatStrings.resultTitle,
          style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
    ];
    if (r.status == ZakatStatus.missingPrice) {
      children.add(const Text(ZakatStrings.missingPrice));
    } else {
      children.addAll(<Widget>[
        _row(ZakatStrings.totalAssets, _taka(r.totalAssets)),
        _row(ZakatStrings.debtsShown, _taka(r.debts)),
        _row(ZakatStrings.netWealth, _taka(r.netWealth)),
        _row(ZakatStrings.nisabValue, _taka(r.nisabValue)),
        const Divider(),
        if (r.status == ZakatStatus.due) ...<Widget>[
          const Text(ZakatStrings.due),
          const SizedBox(height: 8),
          _row(ZakatStrings.zakatDue, _taka(r.zakatDue), bold: true),
        ] else
          const Text(ZakatStrings.notDue),
      ]);
    }
    return Card(
      key: const Key('zakat-result'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text(ZakatStrings.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            color: scheme.tertiaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(ZakatStrings.reviewBanner),
            ),
          ),
          const SizedBox(height: 16),
          _heading(ZakatStrings.basisTitle),
          SegmentedButton<NisabBasis>(
            segments: const <ButtonSegment<NisabBasis>>[
              ButtonSegment<NisabBasis>(
                value: NisabBasis.silver,
                label: Text(ZakatStrings.basisSilver),
              ),
              ButtonSegment<NisabBasis>(
                value: NisabBasis.gold,
                label: Text(ZakatStrings.basisGold),
              ),
            ],
            selected: <NisabBasis>{_basis},
            onSelectionChanged: (Set<NisabBasis> s) =>
                setState(() => _basis = s.first),
          ),
          const SizedBox(height: 16),
          _heading(ZakatStrings.assetsTitle),
          _field('cash', ZakatStrings.cash),
          _field('goldGrams', ZakatStrings.goldGrams),
          _field('silverGrams', ZakatStrings.silverGrams),
          _field('goods', ZakatStrings.businessGoods),
          _field('receivables', ZakatStrings.receivables),
          _heading(ZakatStrings.pricesTitle),
          _field('goldPrice', ZakatStrings.goldPrice),
          _field('silverPrice', ZakatStrings.silverPrice),
          _heading(ZakatStrings.debtsTitle),
          _field('debts', ZakatStrings.debts),
          const SizedBox(height: 4),
          FilledButton(
            key: const Key('zakat-calc'),
            onPressed: _calculate,
            child: const Text(ZakatStrings.calculate),
          ),
          const SizedBox(height: 16),
          if (_badInput)
            Text(
              ZakatStrings.badNumber,
              key: const Key('zakat-bad'),
              style: TextStyle(color: scheme.error),
            ),
          if (_result != null) _resultCard(_result!),
          const SizedBox(height: 16),
          const Text(ZakatStrings.hawlNote),
          const SizedBox(height: 8),
          Text(
            ZakatStrings.privacyNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}