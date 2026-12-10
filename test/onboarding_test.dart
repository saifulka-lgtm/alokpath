import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/onboarding/data/shared_prefs_onboarding_store.dart';
import 'package:alokpath/features/onboarding/domain/onboarding_store.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/onboarding_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices servicesWith(OnboardingStore store) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      onboarding: store,
    );
  }

  test('মেমরি স্টোর: ডিফল্টে দেখা হয়েছে; seen:false দিলে হয়নি, তারপর দেখা হয়', () async {
    expect(await MemoryOnboardingStore().seen(), isTrue);
    final MemoryOnboardingStore s = MemoryOnboardingStore(seen: false);
    expect(await s.seen(), isFalse);
    await s.markSeen();
    expect(await s.seen(), isTrue);
  });

  test('SharedPrefs স্টোর: প্রথমে দেখা হয়নি; চিহ্ন দিলে নতুন স্টোরেও দেখা যায়', () async {
    expect(await SharedPrefsOnboardingStore().seen(), isFalse);
    await SharedPrefsOnboardingStore().markSeen();
    expect(await SharedPrefsOnboardingStore().seen(), isTrue);
  });

  test('স্বাগত-পাতার লেখা: শিরোনাম ও লাইনের সংখ্যা মেলে', () {
    expect(OnboardingStrings.titles.length, OnboardingStrings.lines.length);
    for (final List<String> page in OnboardingStrings.lines) {
      expect(page, isNotEmpty);
    }
  });

  testWidgets('ডিফল্টে স্বাগত-পাতা আসে না; সরাসরি ট্যাব দেখা যায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);
    expect(find.byKey(const Key('onb-next')), findsNothing);
    expect(navLabel(AppStrings.tabPrayer), findsWidgets);
  });

  testWidgets('প্রথমবার: ৪টি পাতা পেরিয়ে "শুরু করুন" চাপলে মূল পর্দা আসে ও চিহ্ন থাকে',
      (WidgetTester tester) async {
    final MemoryOnboardingStore store = MemoryOnboardingStore(seen: false);
    await tester.pumpWidget(
      AlokpathApp(services: servicesWith(store), showOnboarding: true),
    );
    await settle(tester);

    expect(find.byKey(const Key('onb-title-0')), findsOneWidget);
    expect(find.byKey(const Key('onb-skip')), findsOneWidget);

    for (int i = 1; i < OnboardingStrings.titles.length; i++) {
      await tester.tap(find.byKey(const Key('onb-next')));
      await settle(tester);
      expect(find.byKey(Key('onb-title-$i')), findsOneWidget);
    }

    // শেষ পাতায় "এড়িয়ে যান" নেই এবং বোতামে "শুরু করুন" লেখা।
    expect(find.byKey(const Key('onb-skip')), findsNothing);
    expect(find.text(OnboardingStrings.start), findsOneWidget);

    await tester.tap(find.byKey(const Key('onb-next')));
    await settle(tester);

    expect(navLabel(AppStrings.tabPrayer), findsWidgets);
    expect(await store.seen(), isTrue);
  });

  testWidgets('"এড়িয়ে যান" চাপলে সরাসরি মূল পর্দা আসে ও চিহ্ন থাকে',
      (WidgetTester tester) async {
    final MemoryOnboardingStore store = MemoryOnboardingStore(seen: false);
    await tester.pumpWidget(
      AlokpathApp(services: servicesWith(store), showOnboarding: true),
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('onb-skip')));
    await settle(tester);

    expect(find.byKey(const Key('onb-next')), findsNothing);
    expect(navLabel(AppStrings.tabPrayer), findsWidgets);
    expect(await store.seen(), isTrue);
  });
}