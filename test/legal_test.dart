import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/legal_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> openAbout(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);
    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(AppStrings.about));
    await settle(tester);
  }

  test('লেখার গঠন: প্রতিটি অংশে শিরোনাম ও অন্তত একটি লাইন', () {
    for (final LegalSection s in <LegalSection>[
      ...LegalStrings.privacySections,
      ...LegalStrings.sourcesSections,
    ]) {
      expect(s.title.trim(), isNotEmpty);
      expect(s.lines, isNotEmpty, reason: s.title);
    }
  });

  test('গোপনীয়তা নীতিতে ইমেইল আছে; উৎসে QF ও "নমুনা" স্পষ্ট', () {
    final String privacy = LegalStrings.privacySections
        .expand((LegalSection s) => s.lines)
        .join('\n');
    final String sources = LegalStrings.sourcesSections
        .expand((LegalSection s) => <String>[s.title, ...s.lines])
        .join('\n');

    expect(privacy, contains('saiful.ka@gmail.com'));
    expect(sources, contains('Quran.Foundation'));
    expect(sources, contains('নমুনা'));
  });

  test('নীতিতে ব্যাকআপ ও যাকাত আছে; যাকাত "যাচাই বাকি" বলা আছে', () {
    final String privacyTitles = LegalStrings.privacySections
        .map((LegalSection s) => s.title)
        .join('\n');
    final String sourceTitles = LegalStrings.sourcesSections
        .map((LegalSection s) => s.title)
        .join('\n');

    expect(privacyTitles, contains('ব্যাকআপ'));
    expect(privacyTitles, contains('যাকাত'));
    expect(sourceTitles, contains('যাকাত'));
    expect(sourceTitles, contains('যাচাই বাকি'));
  });

  test('নীতিতে তাসবিহ, নামাজ ও রোজার হিসাব ফোনে থাকে বলা আছে', () {
    final LegalSection stored = LegalStrings.privacySections.firstWhere(
      (LegalSection s) => s.title.startsWith('ফোনে যা সংরক্ষিত'),
    );
    final String lines = stored.lines.join('\n');
    expect(lines, contains('তাসবিহ'));
    expect(lines, contains('নামাজের হিসাব'));
    expect(lines, contains('রোজার হিসাব'));
    expect(LegalStrings.aboutPrivacyShort, contains('রোজার হিসাব'));
  });

  testWidgets('"আমাদের সম্পর্কে" থেকে গোপনীয়তা নীতি খোলে', (WidgetTester tester) async {
    await openAbout(tester);

    await tester.scrollUntilVisible(find.text(LegalStrings.openPrivacy), 200);
    await tester.tap(find.text(LegalStrings.openPrivacy));
    await settle(tester);

    expect(find.text(LegalStrings.privacyTitle), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining(LegalStrings.contactEmail), 300);
    expect(find.textContaining(LegalStrings.contactEmail), findsOneWidget);
  });

  testWidgets('"আমাদের সম্পর্কে" থেকে উৎস ও স্বীকৃতি খোলে', (WidgetTester tester) async {
    await openAbout(tester);

    await tester.scrollUntilVisible(find.text(LegalStrings.openSources), 200);
    await tester.tap(find.text(LegalStrings.openSources));
    await settle(tester);

    expect(find.text(LegalStrings.sourcesTitle), findsOneWidget);
    expect(find.text(LegalStrings.sourcesSections.first.title), findsOneWidget);
  });
}