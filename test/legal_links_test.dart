import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/features/legal/presentation/legal_doc_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/legal_strings.dart';

import 'test_helpers.dart';

Widget _doc({List<LegalLink> links = const <LegalLink>[], LinkOpener? opener}) {
  return MaterialApp(
    home: LegalDocScreen(
      title: 'শিরোনাম',
      intro: 'ভূমিকা',
      sections: const <LegalSection>[
        LegalSection('অংশ', <String>['একটি লাইন']),
      ],
      links: links,
      opener: opener,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('উৎসের লিংক: tanzil.net আছে, সব https', () {
    expect(LegalStrings.sourceLinks, isNotEmpty);
    for (final LegalLink l in LegalStrings.sourceLinks) {
      expect(l.url, startsWith('https://'), reason: l.label);
      expect(Uri.parse(l.url).host, isNotEmpty, reason: l.label);
    }
    expect(
      LegalStrings.sourceLinks.any((LegalLink l) => Uri.parse(l.url).host == 'tanzil.net'),
      isTrue,
    );
  });

  testWidgets('লিংক না দিলে "লিংক" কার্ড আসে না', (WidgetTester tester) async {
    await tester.pumpWidget(_doc());
    await tester.pump();

    expect(find.text(LegalStrings.linksTitle), findsNothing);
  });

  testWidgets('লিংকে চাপলে সঠিক ঠিকানা খোলার চেষ্টা হয়', (WidgetTester tester) async {
    final List<Uri> opened = <Uri>[];
    await tester.pumpWidget(_doc(
      links: LegalStrings.sourceLinks,
      opener: (Uri uri) async {
        opened.add(uri);
        return true;
      },
    ));
    await tester.pump();

    expect(find.text(LegalStrings.linksTitle), findsOneWidget);
    await tester.tap(find.text(LegalStrings.sourceLinks.first.label));
    await tester.pump();

    expect(opened, <Uri>[Uri.parse(LegalStrings.sourceLinks.first.url)]);
    expect(find.textContaining(LegalStrings.linkOpenFailed), findsNothing);
  });

  testWidgets('না খুললে ঠিকানাসহ বার্তা দেখায়', (WidgetTester tester) async {
    await tester.pumpWidget(_doc(
      links: LegalStrings.sourceLinks,
      opener: (Uri uri) async => false,
    ));
    await tester.pump();

    await tester.tap(find.text(LegalStrings.sourceLinks.first.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('${LegalStrings.linkOpenFailed} ${LegalStrings.sourceLinks.first.display}'),
      findsOneWidget,
    );
  });

  testWidgets('খোলার সময় ত্রুটি হলেও অ্যাপ ভাঙে না, বার্তা দেখায়', (WidgetTester tester) async {
    await tester.pumpWidget(_doc(
      links: LegalStrings.sourceLinks,
      opener: (Uri uri) async => throw StateError('নেই'),
    ));
    await tester.pump();

    await tester.tap(find.text(LegalStrings.sourceLinks.first.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining(LegalStrings.linkOpenFailed), findsOneWidget);
  });

  testWidgets('"আমাদের সম্পর্কে" → উৎস পাতায় লিংক কার্ড আছে', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);
    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(AppStrings.about));
    await settle(tester);
    await tester.tap(find.text(LegalStrings.openSources));
    await settle(tester);

    await tester.scrollUntilVisible(find.text(LegalStrings.linksTitle), 300);
    expect(find.text(LegalStrings.linksTitle), findsOneWidget);
    expect(find.text(LegalStrings.sourceLinks.first.label), findsOneWidget);
  });
}