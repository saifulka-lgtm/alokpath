import 'package:adhan_dart/adhan_dart.dart' as adhan;

import 'package:alokpath/features/prayer/domain/district.dart';

enum PrayerKind { fajr, sunrise, dhuhr, asr, maghrib, isha }

class PrayerEntry {
  const PrayerEntry(this.kind, this.time);

  final PrayerKind kind;

  /// বাংলাদেশের ঘড়ির সময় (UTC+৬)। হিসাবের সুবিধার জন্য এটি UTC-চিহ্নিত
  /// DateTime-এ রাখা হয়েছে, কিন্তু ঘণ্টা-মিনিট বাংলাদেশের ঘড়ির।
  final DateTime time;
}

/// ইমাম সাহেবের পরামর্শে (ইসলামিক ফাউন্ডেশনের সূচির সাথে মিলিয়ে) নিরাপত্তা-সময়।
/// যোহর: সূর্য মাথার ওপরে আসার ১ মিনিট পরে। মাগরিব: সূর্যাস্তের ২ মিনিট পরে।
/// সাহরীর শেষ: ফজর শুরুর ১ মিনিট আগে।
const Duration dhuhrSafety = Duration(minutes: 1);
const Duration maghribSafety = Duration(minutes: 2);
const Duration sahriBeforeFajr = Duration(minutes: 1);

class DayPrayerTimes {
  const DayPrayerTimes(
    this.entries, {
    required this.sunset,
    required this.sahriEnd,
  });

  final List<PrayerEntry> entries;

  /// সাহরীর শেষ সময় (ফজরের ১ মিনিট আগে), বাংলাদেশের ঘড়ির।
  final DateTime sahriEnd;

  /// সূর্যাস্ত (আনুমানিক হিসাব, বাংলাদেশের ঘড়ির)। ওয়াক্ত নয়।
  final DateTime sunset;

  DateTime timeOf(PrayerKind kind) {
    return entries.firstWhere((PrayerEntry e) => e.kind == kind).time;
  }
}

/// নিষিদ্ধ সময়ের একটি ফালি (নামাজ পড়া মাকরূহ)। বাংলাদেশের ঘড়ির।
class ForbiddenWindow {
  const ForbiddenWindow(this.kind, this.start, this.end);

  final ForbiddenKind kind;
  final DateTime start;
  final DateTime end;
}

enum ForbiddenKind { afterSunrise, beforeDhuhr, beforeSunset }

/// ইমাম সাহেবের সূচির নিচের নিয়ম: সূর্যোদয়ের পর ১৫ মিনিট; যোহরের ওয়াক্ত
/// শুরুর ৫ মিনিট আগে; সূর্যাস্তের আগে ১৫ মিনিট (সেদিনের আসর বাকি থাকলে পড়া যাবে)।
List<ForbiddenWindow> forbiddenWindows(DayPrayerTimes t) {
  final DateTime sunrise = t.timeOf(PrayerKind.sunrise);
  final DateTime dhuhr = t.timeOf(PrayerKind.dhuhr);
  return <ForbiddenWindow>[
    ForbiddenWindow(
      ForbiddenKind.afterSunrise,
      sunrise,
      sunrise.add(const Duration(minutes: 15)),
    ),
    ForbiddenWindow(
      ForbiddenKind.beforeDhuhr,
      dhuhr.subtract(const Duration(minutes: 5)),
      dhuhr,
    ),
    ForbiddenWindow(
      ForbiddenKind.beforeSunset,
      t.sunset.subtract(const Duration(minutes: 15)),
      t.sunset,
    ),
  ];
}

/// [now] যে নিষিদ্ধ সময়ের ভেতরে পড়ে সেটি; কোনোটিতে না পড়লে null। শুরু ধরা, শেষ ধরা নয়।
ForbiddenWindow? activeForbidden(List<ForbiddenWindow> windows, DateTime now) {
  for (final ForbiddenWindow w in windows) {
    if (!now.isBefore(w.start) && now.isBefore(w.end)) return w;
  }
  return null;
}

class NextPrayer {
  const NextPrayer(this.kind, this.time);

  final PrayerKind kind;
  final DateTime time;
}

/// বাংলাদেশের সময় = UTC + ৬ ঘণ্টা (স্থির)।
const Duration bangladeshOffset = Duration(hours: 6);

/// এখনকার বাংলাদেশের ঘড়ির সময়। ফোনের টাইমজোন যা-ই হোক, ফল একই।
DateTime bangladeshNow() => DateTime.now().toUtc().add(bangladeshOffset);

class PrayerCalculator {
  const PrayerCalculator();

  /// একটি দিনের ছয় সময় ও সূর্যাস্ত হিসাব করে। bdDate-এর বছর-মাস-দিন ব্যবহার হয়।
  DayPrayerTimes timesFor(District district, DateTime bdDate) {
    final adhan.Coordinates coordinates =
        adhan.Coordinates(district.latitude, district.longitude);

    // শুরুর অনুমান: করাচি পদ্ধতি + হানাফি আসর।
    final adhan.CalculationParameters params =
        adhan.CalculationMethodParameters.karachi();
    params.madhab = adhan.Madhab.hanafi;

    final DateTime date = DateTime(bdDate.year, bdDate.month, bdDate.day);
    final adhan.PrayerTimes pt = adhan.PrayerTimes(
      coordinates: coordinates,
      date: date,
      calculationParameters: params,
    );

    DateTime toBd(DateTime? utcTime) {
      if (utcTime == null) {
        throw StateError('এই এলাকায় সময় গণনা করা যায়নি');
      }
      return utcTime.toUtc().add(bangladeshOffset);
    }

    return DayPrayerTimes(
      <PrayerEntry>[
        PrayerEntry(PrayerKind.fajr, toBd(pt.fajr)),
        PrayerEntry(PrayerKind.sunrise, toBd(pt.sunrise)),
        PrayerEntry(PrayerKind.dhuhr, toBd(pt.dhuhr).add(dhuhrSafety)),
        PrayerEntry(PrayerKind.asr, toBd(pt.asr)),
        PrayerEntry(PrayerKind.maghrib, toBd(pt.maghrib).add(maghribSafety)),
        PrayerEntry(PrayerKind.isha, toBd(pt.isha)),
      ],
      sunset: toBd(pt.sunset),
      sahriEnd: toBd(pt.fajr).subtract(sahriBeforeFajr),
    );
  }

  /// bdNow-এর পরের ওয়াক্ত। সূর্যোদয় ওয়াক্ত নয়, তাই বাদ।
  /// আজকের সব শেষ হলে আগামীকালের ফজর।
  NextPrayer nextPrayer(District district, DateTime bdNow) {
    final DayPrayerTimes today = timesFor(district, bdNow);
    for (final PrayerEntry e in today.entries) {
      if (e.kind == PrayerKind.sunrise) continue;
      if (e.time.isAfter(bdNow)) {
        return NextPrayer(e.kind, e.time);
      }
    }
    final DayPrayerTimes tomorrow =
        timesFor(district, bdNow.add(const Duration(days: 1)));
    return NextPrayer(PrayerKind.fajr, tomorrow.timeOf(PrayerKind.fajr));
  }
}