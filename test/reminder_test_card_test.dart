import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/reminder_test_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('নকল স্কেজিউলারে পরীক্ষার কার্ড দেখা যায় না', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);
    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(AppStrings.settings));
    await settle(tester);

    expect(find.text(ReminderTestStrings.button), findsNothing);
    expect(find.text(ReminderTestStrings.title), findsNothing);
  });
}