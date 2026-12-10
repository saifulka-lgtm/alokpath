import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/zakat/domain/zakat_calculator.dart';
import 'package:alokpath/features/zakat/presentation/zakat_screen.dart';

void main() {
  group('calculateZakat', () {
    test('রূপার নেসাব পূর্ণ হলে ২.৫% যাকাত', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(cash: 100000, silverPricePerGram: 100),
      );
      expect(r.status, ZakatStatus.due);
      expect(r.nisabValue, 61236.0);
      expect(r.netWealth, 100000.0);
      expect(r.zakatDue, 2500.0);
    });

    test('নেসাবের কম হলে যাকাত নেই', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(cash: 50000, silverPricePerGram: 100),
      );
      expect(r.status, ZakatStatus.notDue);
      expect(r.zakatDue, 0.0);
    });

    test('দেনা বাদ দিয়ে নিট সম্পদ ধরা হয়', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(cash: 100000, debts: 60000, silverPricePerGram: 100),
      );
      expect(r.netWealth, 40000.0);
      expect(r.status, ZakatStatus.notDue);
    });

    test('দেনা সম্পদের বেশি হলে নিট সম্পদ ০', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(cash: 1000, debts: 5000, silverPricePerGram: 100),
      );
      expect(r.netWealth, 0.0);
      expect(r.status, ZakatStatus.notDue);
    });

    test('সোনা, রূপা, ব্যবসা ও পাওনা মিলিয়ে মোট', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(
          cash: 10000,
          goldGrams: 10,
          silverGrams: 100,
          goldPricePerGram: 1000,
          silverPricePerGram: 100,
          businessGoods: 20000,
          receivables: 5000,
        ),
      );
      expect(r.totalAssets, 55000.0);
    });

    test('সোনার ভিত্তিতে নেসাব', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(cash: 1000000, goldPricePerGram: 10000),
        basis: NisabBasis.gold,
      );
      expect(r.nisabValue, 874800.0);
      expect(r.status, ZakatStatus.due);
      expect(r.zakatDue, 25000.0);
    });

    test('নেসাবের ধাতুর দাম না থাকলে missingPrice', () {
      final ZakatResult r = calculateZakat(const ZakatInput(cash: 100000));
      expect(r.status, ZakatStatus.missingPrice);
      expect(r.zakatDue, 0.0);
    });

    test('সোনা আছে কিন্তু সোনার দাম নেই হলে missingPrice', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(goldGrams: 10, silverPricePerGram: 100),
      );
      expect(r.status, ZakatStatus.missingPrice);
    });

    test('নেসাবের মান ZakatConfig থেকে বদলানো যায়', () {
      final ZakatResult r = calculateZakat(
        const ZakatInput(cash: 20000, silverPricePerGram: 100),
        config: const ZakatConfig(silverNisabGrams: 100),
      );
      expect(r.nisabValue, 10000.0);
      expect(r.status, ZakatStatus.due);
      expect(r.zakatDue, 500.0);
    });

    test('ঋণাত্মক সংখ্যা দিলে ArgumentError', () {
      expect(
        () => calculateZakat(const ZakatInput(cash: -1)),
        throwsArgumentError,
      );
    });
  });

  group('parseAmount', () {
    test('বাংলা অঙ্ক, কমা ও দশমিক', () {
      expect(parseAmount('১,২৫,০০০'), 125000.0);
      expect(parseAmount('১২.৫'), 12.5);
      expect(parseAmount('100'), 100.0);
    });

    test('ফাঁকা = ০, ভুল লেখা = null', () {
      expect(parseAmount(''), 0.0);
      expect(parseAmount('  '), 0.0);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount('1.2.3'), isNull);
      expect(parseAmount('-5'), isNull);
    });
  });

  group('ZakatScreen', () {
    Future<void> openScreen(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: ZakatScreen()));
    }

    testWidgets('বাংলা অঙ্কে লিখে হিসাব করলে ২,৫০০ টাকা দেখায়', (tester) async {
      await openScreen(tester);
      await tester.enterText(find.byKey(const Key('zakat-cash')), '১০০০০০');
      await tester.enterText(find.byKey(const Key('zakat-silverPrice')), '১০০');
      await tester.tap(find.byKey(const Key('zakat-calc')));
      await tester.pump();
      expect(find.byKey(const Key('zakat-result')), findsOneWidget);
      expect(find.text('২,৫০০ টাকা'), findsOneWidget);
    });

    testWidgets('ভুল সংখ্যা লিখলে ত্রুটির বার্তা, ফলাফল নেই', (tester) async {
      await openScreen(tester);
      await tester.enterText(find.byKey(const Key('zakat-cash')), 'abc');
      await tester.tap(find.byKey(const Key('zakat-calc')));
      await tester.pump();
      expect(find.byKey(const Key('zakat-bad')), findsOneWidget);
      expect(find.byKey(const Key('zakat-result')), findsNothing);
    });
  });
}