import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/features/settings/domain/settings_store.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('SettingsController', () {
    test('কিছু সংরক্ষিত না থাকলে ডিফল্ট: ঢাকা ও স্বাভাবিক আকার', () async {
      final SettingsController c = SettingsController(MemorySettingsStore());
      await c.load();

      expect(c.district.id, 'dhaka');
      expect(c.textScale, 1.0);
    });

    test('এলাকা ও আকার বদলালে সংরক্ষণ হয় এবং নতুন কন্ট্রোলার তা পড়ে', () async {
      final MemorySettingsStore store = MemorySettingsStore();
      final SettingsController c = SettingsController(store);

      await c.setDistrict(districtById('chattogram'));
      await c.setTextScale(1.15);

      expect(store.districtId, 'chattogram');
      expect(store.textScale, 1.15);

      final SettingsController again = SettingsController(store);
      await again.load();
      expect(again.district.id, 'chattogram');
      expect(again.textScale, 1.15);
    });

    test('ভুল সংরক্ষিত মান পেলে ডিফল্টে ফেরে, গ্রহণযোগ্য নয় এমন আকার দিলে ArgumentError',
        () async {
      final SettingsController c = SettingsController(
        MemorySettingsStore(districtId: 'অজানা', textScale: 9.0),
      );
      await c.load();

      expect(c.district.id, 'dhaka');
      expect(c.textScale, 1.0);
      expect(() => c.setTextScale(2.0), throwsArgumentError);
    });

    test('বদলালে শ্রোতাদের জানায়', () async {
      final SettingsController c = SettingsController(MemorySettingsStore());
      int calls = 0;
      c.addListener(() => calls++);

      await c.setTextScale(1.3);

      expect(calls, 1);
    });
  });

  testWidgets('সেটিংস স্ক্রিনে এলাকা বদলানো যায়', (WidgetTester tester) async {
    final AppServices services = makeServices();
    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(AppStrings.settings));
    await settle(tester);

    await tester.tap(find.text(AppStrings.areaSetting));
    await settle(tester);
    await tester.tap(find.text('চট্টগ্রাম'));
    await settle(tester);

    expect(services.settings.district.id, 'chattogram');
  });

  testWidgets('সেটিংস স্ক্রিনে লেখার আকার বদলানো যায়', (WidgetTester tester) async {
    final AppServices services = makeServices();
    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(AppStrings.settings));
    await settle(tester);

    await tester.tap(find.text(AppStrings.textSizeLarge));
    await settle(tester);

    expect(services.settings.textScale, 1.15);
  });
}