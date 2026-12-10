import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/qibla/domain/qibla_calculator.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:flutter/material.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('qiblaBearing', () {
    // মান: আলাদা গাণিতিক সূত্রে (বৃহৎ-বৃত্ত দিক) হিসাব করে মিলিয়ে নেওয়া।
    const Map<String, double> expected = <String, double>{
      'dhaka': 277.57,
      'chattogram': 279.26,
      'rajshahi': 276.48,
      'khulna': 278.24,
      'barishal': 278.59,
      'sylhet': 277.01,
      'rangpur': 275.34,
      'mymensingh': 276.69,
    };

    test('আট বিভাগীয় শহরের কোণ প্রত্যাশিত মানের ০.২ ডিগ্রির মধ্যে', () {
      for (final MapEntry<String, double> e in expected.entries) {
        final double b = qiblaBearing(districtById(e.key));
        expect(b, closeTo(e.value, 0.2), reason: e.key);
      }
    });

    test('সব কোণ ০ থেকে ৩৬০-এর মধ্যে এবং পশ্চিম দিকে', () {
      for (final District d in kDistricts) {
        final double b = qiblaBearing(d);
        expect(b >= 0 && b < 360, isTrue);
        expect(compassDirectionBn(b), 'পশ্চিম', reason: d.id);
      }
    });
  });

  group('compassDirectionBn', () {
    test('৮ দিকের সীমা', () {
      expect(compassDirectionBn(0), 'উত্তর');
      expect(compassDirectionBn(22.4), 'উত্তর');
      expect(compassDirectionBn(22.5), 'উত্তর-পূর্ব');
      expect(compassDirectionBn(90), 'পূর্ব');
      expect(compassDirectionBn(135), 'দক্ষিণ-পূর্ব');
      expect(compassDirectionBn(180), 'দক্ষিণ');
      expect(compassDirectionBn(225), 'দক্ষিণ-পশ্চিম');
      expect(compassDirectionBn(270), 'পশ্চিম');
      expect(compassDirectionBn(315), 'উত্তর-পশ্চিম');
      expect(compassDirectionBn(359), 'উত্তর');
    });

    test('ঋণাত্মক ও ৩৬০-এর বেশি কোণও কাজ করে', () {
      expect(compassDirectionBn(-90), 'পশ্চিম');
      expect(compassDirectionBn(450), 'পূর্ব');
    });
  });

  testWidgets('কিবলা স্ক্রিনে এলাকা ও কোণ দেখায়, এলাকা বদলালে কোণ বদলায়',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppServices services = makeServices();
    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabQibla).first);
    await settle(tester);

    expect(find.text('ঢাকা'), findsWidgets);
    expect(find.textContaining('২৭৭.৭'), findsOneWidget);

    await services.settings.setDistrict(districtById('chattogram'));
    await settle(tester);

    expect(find.textContaining('২৭৯.৩'), findsOneWidget);
  });
}