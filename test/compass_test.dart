import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/qibla/domain/compass_feed.dart';
import 'package:alokpath/features/qibla/domain/qibla_calculator.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/qibla_strings.dart';

import 'test_helpers.dart';

/// নকল কম্পাস: টেস্ট থেকে ইচ্ছামতো পাঠ পাঠানো যায়।
class FakeCompassFeed implements CompassFeed {
  FakeCompassFeed({this.available = true});

  final bool available;
  int listens = 0;
  late final StreamController<CompassSample> controller =
      StreamController<CompassSample>.broadcast(onListen: () => listens++);

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<CompassSample> samples() => controller.stream;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  AppServices servicesWith(FakeCompassFeed feed) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      compassFeed: feed,
    );
  }

  Future<void> openQibla(WidgetTester tester, FakeCompassFeed feed) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(feed.controller.close);
    await tester.pumpWidget(AlokpathApp(services: servicesWith(feed)));
    await settle(tester);
    await tester.tap(navLabel(AppStrings.tabQibla).first);
    await settle(tester);
  }

  final double dhakaBearing = qiblaBearing(districtById('dhaka'));

  testWidgets('কিবলা ট্যাব খোলার আগে সেন্সর চালু হয় না, খুললে হয়', (WidgetTester tester) async {
    final FakeCompassFeed feed = FakeCompassFeed();
    addTearDown(feed.controller.close);
    await tester.pumpWidget(AlokpathApp(services: servicesWith(feed)));
    await settle(tester);
    expect(feed.listens, 0);

    await tester.tap(navLabel(AppStrings.tabQibla).first);
    await settle(tester);
    expect(feed.listens, 1);

    // অন্য ট্যাবে গেলে শোনা বন্ধ।
    await tester.tap(navLabel(AppStrings.tabPrayer).first);
    await settle(tester);
    expect(feed.controller.hasListener, isFalse);
  });

  testWidgets('কিবলার দিকে ফোন থাকলে "মুখ করে আছেন" দেখায়', (WidgetTester tester) async {
    final FakeCompassFeed feed = FakeCompassFeed();
    await openQibla(tester, feed);

    feed.controller.add(CompassSample(
      heading: dhakaBearing,
      accuracyDegrees: 4,
      needsCalibration: false,
    ));
    await settle(tester);

    expect(find.textContaining(QiblaStrings.facing), findsOneWidget);
  });

  testWidgets('উত্তরমুখী ফোনে কিবলা বাঁয়ে (পশ্চিমে), তাই "বাঁয়ে ঘুরুন" দেখায়',
      (WidgetTester tester) async {
    final FakeCompassFeed feed = FakeCompassFeed();
    await openQibla(tester, feed);

    feed.controller.add(const CompassSample(
      heading: 0,
      accuracyDegrees: -1,
      needsCalibration: false,
    ));
    await settle(tester);

    expect(find.textContaining(QiblaStrings.turnLeft), findsOneWidget);
    expect(find.textContaining(QiblaStrings.turnRight), findsNothing);
  });

  testWidgets('ক্যালিব্রেশন দরকার হলে সতর্কবার্তা দেখায়', (WidgetTester tester) async {
    final FakeCompassFeed feed = FakeCompassFeed();
    await openQibla(tester, feed);

    feed.controller.add(const CompassSample(
      heading: 90,
      accuracyDegrees: 30,
      needsCalibration: true,
    ));
    await settle(tester);

    expect(find.text(QiblaStrings.calibrate), findsOneWidget);
  });

  testWidgets('সেন্সর না থাকলে পরিষ্কার বার্তা, আর কোণ তবুও দেখায়', (WidgetTester tester) async {
    final FakeCompassFeed feed = FakeCompassFeed(available: false);
    await openQibla(tester, feed);

    expect(find.text(QiblaStrings.unavailable), findsOneWidget);
    expect(find.textContaining('২৭৭.৭'), findsOneWidget);
  });
}