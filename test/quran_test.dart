import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

Future<void> openQuranTab(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(AlokpathApp(services: services));
  await settle(tester);
  await tester.tap(navLabel(AppStrings.tabQuran).first);
  await settle(tester);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('কুরআন ট্যাবে নমুনা-সতর্কতা ও সূরা-তালিকা দেখা যায়',
      (WidgetTester tester) async {
    await openQuranTab(tester, makeServices());

    expect(find.text(AppStrings.sampleBanner), findsOneWidget);
    expect(find.text('আল-ফাতিহা'), findsOneWidget);
    expect(find.text('আল-ইখলাস'), findsOneWidget);
    expect(find.text(AppStrings.continueReading), findsNothing);
  });

  testWidgets('সূরা খুললে ৭টি আয়াত দেখা যায়', (WidgetTester tester) async {
    await openQuranTab(tester, makeServices());

    await tester.tap(find.text('আল-ফাতিহা'));
    await settle(tester);

    expect(find.byType(ReaderScreen), findsOneWidget);
    expect(find.byTooltip(AppStrings.bookmark), findsNWidgets(7));
  });

  testWidgets('বুকমার্ক চাপলে জমা হয়', (WidgetTester tester) async {
    final AppServices services = makeServices();
    await openQuranTab(tester, services);

    await tester.tap(find.text('আল-ফাতিহা'));
    await settle(tester);
    expect(find.byIcon(Icons.bookmark), findsNothing);

    await tester.tap(find.byTooltip(AppStrings.bookmark).first);
    await settle(tester);

    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    expect(await services.bookmarks.all(), <String>['1:1']);
  });

  testWidgets('"এখানে পড়া শেষ" চাপলে কুরআন ট্যাবে শেষ-পড়া কার্ড আসে ও চালিয়ে যাওয়া যায়',
      (WidgetTester tester) async {
    final AppServices services = makeServices();
    await openQuranTab(tester, services);

    await tester.tap(find.text('আল-ফাতিহা'));
    await settle(tester);
    await tester.tap(find.byTooltip(AppStrings.markLastRead).at(1));
    await settle(tester);
    expect(await services.progress.load(), '1:2');

    await tester.pageBack();
    await settle(tester);

    expect(
      find.text('শেষ পড়া: সূরা আল-ফাতিহা, আয়াত ২'),
      findsOneWidget,
    );

    await tester.tap(find.text(AppStrings.continueReading));
    await settle(tester);
    expect(find.byType(ReaderScreen), findsOneWidget);
  });
}