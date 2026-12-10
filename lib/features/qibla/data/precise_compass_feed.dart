import 'package:precise_compass/precise_compass.dart';

import 'package:alokpath/features/qibla/domain/compass_feed.dart';

/// ফোনের সেন্সর থেকে আসল কম্পাস পাঠ (precise_compass প্যাকেজ)।
/// চুম্বকীয় উত্তর ব্যবহার হয়, তাই লোকেশন-অনুমতি লাগে না।
class PreciseCompassFeed implements CompassFeed {
  const PreciseCompassFeed();

  @override
  Future<bool> isAvailable() async {
    try {
      final CompassCapabilities caps = await PreciseCompass.capabilities();
      return caps.hasAnyHeadingSource;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<CompassSample> samples() {
    return PreciseCompass.headingStream(
      config: const CompassConfig(reference: HeadingReference.magnetic),
    )
        .where((CompassReading r) => r.hasHeading)
        .map(
          (CompassReading r) => CompassSample(
            heading: r.headingMagnetic ?? r.heading,
            accuracyDegrees: r.accuracyDegrees,
            needsCalibration: r.shouldCalibrate,
          ),
        );
  }
}