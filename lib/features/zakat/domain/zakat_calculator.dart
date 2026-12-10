// যাকাতের হিসাব। এখানে শুধু গণিত আছে; কোনো ফিকহি সিদ্ধান্ত নেই।
// নেসাবের মান ও হার ZakatConfig-এ এক জায়গায় আছে। ইমাম সাহেব ঠিক করে
// দিলে শুধু ওখানে বদলাতে হবে।

enum NisabBasis { silver, gold }

enum ZakatStatus { missingPrice, notDue, due }

class ZakatConfig {
  const ZakatConfig({
    this.silverNisabGrams = 612.36,
    this.goldNisabGrams = 87.48,
    this.rate = 0.025,
  });

  /// ৫২.৫ তোলা রূপা (ধরে নেওয়া মান; যাচাই বাকি)।
  final double silverNisabGrams;

  /// ৭.৫ তোলা সোনা (ধরে নেওয়া মান; যাচাই বাকি)।
  final double goldNisabGrams;

  /// ২.৫% = ০.০২৫।
  final double rate;
}

class ZakatInput {
  const ZakatInput({
    this.cash = 0,
    this.goldGrams = 0,
    this.silverGrams = 0,
    this.goldPricePerGram = 0,
    this.silverPricePerGram = 0,
    this.businessGoods = 0,
    this.receivables = 0,
    this.debts = 0,
  });

  final double cash;
  final double goldGrams;
  final double silverGrams;
  final double goldPricePerGram;
  final double silverPricePerGram;
  final double businessGoods;
  final double receivables;
  final double debts;

  void validate() {
    final List<double> all = <double>[
      cash,
      goldGrams,
      silverGrams,
      goldPricePerGram,
      silverPricePerGram,
      businessGoods,
      receivables,
      debts,
    ];
    for (final double v in all) {
      if (v.isNaN || v.isInfinite || v < 0) {
        throw ArgumentError('সংখ্যা ঋণাত্মক বা অবৈধ হতে পারে না: $v');
      }
    }
  }
}

class ZakatResult {
  const ZakatResult({
    required this.status,
    required this.totalAssets,
    required this.debts,
    required this.netWealth,
    required this.nisabValue,
    required this.zakatDue,
  });

  final ZakatStatus status;
  final double totalAssets;
  final double debts;
  final double netWealth;
  final double nisabValue;
  final double zakatDue;
}

double _round2(double v) => (v * 100).round() / 100;

ZakatResult calculateZakat(
  ZakatInput input, {
  NisabBasis basis = NisabBasis.silver,
  ZakatConfig config = const ZakatConfig(),
}) {
  input.validate();

  final double goldValue = input.goldGrams * input.goldPricePerGram;
  final double silverValue = input.silverGrams * input.silverPricePerGram;
  final double total = input.cash +
      goldValue +
      silverValue +
      input.businessGoods +
      input.receivables;
  final double net = total - input.debts;

  final bool silverBasis = basis == NisabBasis.silver;
  final double basisGrams =
      silverBasis ? config.silverNisabGrams : config.goldNisabGrams;
  final double basisPrice =
      silverBasis ? input.silverPricePerGram : input.goldPricePerGram;
  final double nisabValue = _round2(basisGrams * basisPrice);

  final bool missingPrice = basisPrice <= 0 ||
      (input.goldGrams > 0 && input.goldPricePerGram <= 0) ||
      (input.silverGrams > 0 && input.silverPricePerGram <= 0);

  ZakatStatus status;
  double zakat = 0;
  if (missingPrice) {
    status = ZakatStatus.missingPrice;
  } else if (net <= 0 || net < nisabValue) {
    status = ZakatStatus.notDue;
  } else {
    status = ZakatStatus.due;
    zakat = _round2(net * config.rate);
  }

  return ZakatResult(
    status: status,
    totalAssets: _round2(total),
    debts: _round2(input.debts),
    netWealth: _round2(net < 0 ? 0 : net),
    nisabValue: nisabValue,
    zakatDue: zakat,
  );
}

/// ব্যবহারকারীর লেখা সংখ্যা পড়ে। বাংলা ও ইংরেজি অঙ্ক, কমা ও দশমিক চলে।
/// ফাঁকা লেখা মানে ০। ভুল লেখা হলে null।
double? parseAmount(String raw) {
  const String bn = '০১২৩৪৫৬৭৮৯';
  final StringBuffer out = StringBuffer();
  for (final String ch in raw.trim().split('')) {
    final int i = bn.indexOf(ch);
    if (i != -1) {
      out.write(i);
    } else if (ch == ',' || ch == ' ' || ch == '،') {
      continue;
    } else {
      out.write(ch);
    }
  }
  final String s = out.toString();
  if (s.isEmpty) return 0;
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(s)) return null;
  return double.parse(s);
}