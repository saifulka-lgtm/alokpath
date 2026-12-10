import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/dua/data/dua_data.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

/// শুধু সূরা ২-এর ২০১ নম্বর আয়াত আছে এমন নকল উৎস (পরীক্ষার জন্য)।
class FakeQuranSource implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => <Chapter>[];

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    if (chapterNumber == 2) {
      return const <Verse>[
        Verse(key: '2:201', arabic: 'نص تجريبي', translation: 'অনুবাদ-পরীক্ষা'),
      ];
    }
    return <Verse>[];
  }
}

AppServices servicesWithFake() {
  return AppServices(
    quranSource: FakeQuranSource(),
    bookmarks: InMemoryBookmarks(),
    progress: InMemoryProgress(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('দোয়ার তালিকা: ৮টি, সব "পর্যালোচিত নয়", রেফারেন্স ঠিক গঠনে', () {
    expect(kDuas.length, 8);
    for (final Dua d in kDuas) {
      expect(d.reviewStatus, ReviewStatus.notReviewed, reason: d.id);
      expect(d.chapterNumber, inInclusiveRange(1, 114), reason: d.id);
      expect(d.verseNumber, greaterThan(0), reason: d.id);
    }
    expect(kDuas.map((Dua d) => d.id).toSet().length, kDuas.length);
  });

  test('referenceBn বাংলা সংখ্যায় লেখে', () {
    expect(kDuas.first.referenceBn, 'সূরা আল-বাকারা (২), আয়াত ২০১');
  });

  testWidgets('উৎসে আয়াত থাকলে দোয়ার পাঠ ও "পর্যালোচিত নয়" দেখা যায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(AlokpathApp(services: servicesWithFake()));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabDua).first);
    await settle(tester);
    await tester.tap(find.text(kDuas.first.titleBn));
    await settle(tester);

    expect(find.text('অনুবাদ-পরীক্ষা'), findsOneWidget);
    expect(find.text('${AppStrings.reviewLabel}: ${AppStrings.reviewNone}'), findsOneWidget);
    expect(find.text(AppStrings.verseNotDownloaded), findsNothing);
  });

  testWidgets('উৎসে আয়াত না থাকলে "এখনো ডাউনলোড হয়নি" দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(AlokpathApp(services: servicesWithFake()));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabDua).first);
    await settle(tester);
    // দ্বিতীয় দোয়া (3:8): নকল উৎসে সূরা ৩ নেই।
    await tester.tap(find.text(kDuas[1].titleBn));
    await settle(tester);

    expect(find.text(AppStrings.verseNotDownloaded), findsOneWidget);
  });

  testWidgets('"আমাদের সম্পর্কে" স্ক্রিন খোলে ও লাইসেন্স-বোতাম আছে',
      (WidgetTester tester) async {
    // "আরও" তালিকা লম্বা হয়েছে, তাই লম্বা পর্দা লাগে।
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabMore).first);
    await settle(tester);
    await tester.tap(find.text(AppStrings.about));
    await settle(tester);

    expect(find.text(AppStrings.aboutStatus), findsOneWidget);

    // বোতামটি স্ক্রিনের নিচে, তাই আগে স্ক্রল করে সামনে আনি।
    await tester.scrollUntilVisible(
      find.text(AppStrings.licenses),
      200,
    );
    expect(find.text(AppStrings.licenses), findsOneWidget);
  });
}