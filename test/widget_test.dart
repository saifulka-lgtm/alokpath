import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('নিচে ৫টি ট্যাব দেখা যায়', (WidgetTester tester) async {
    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);

    expect(navLabel(AppStrings.tabPrayer), findsWidgets);
    expect(navLabel(AppStrings.tabQuran), findsWidgets);
    expect(navLabel(AppStrings.tabDua), findsWidgets);
    expect(navLabel(AppStrings.tabQibla), findsWidgets);
    expect(navLabel(AppStrings.tabMore), findsWidgets);
  });

  testWidgets('নামাজের স্ক্রিনে পরবর্তী ওয়াক্ত ও সূর্যোদয় দেখা যায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);

    expect(find.text(AppStrings.nextPrayer), findsOneWidget);
    expect(find.text(AppStrings.sunrise), findsOneWidget);
    expect(find.text(AppStrings.remaining), findsOneWidget);
  });

  testWidgets('"আরও" তালিকায় বন্ধ ফিচার নেই', (WidgetTester tester) async {
    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);

    expect(find.text(AppStrings.hijri), findsOneWidget);
    expect(find.text(AppStrings.hadith), findsNothing);
    expect(find.text(AppStrings.masala), findsNothing);
    expect(find.text(AppStrings.zakat), findsNothing);
  });
}