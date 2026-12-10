import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/prayer/domain/prayer_calculator.dart';

void main() {
  const PrayerCalculator calculator = PrayerCalculator();
  final District dhaka = districtById('dhaka');

  group('সময়ের ক্রম ও পরিসর (শুদ্ধতার প্রমাণ নয়)', () {
    test('ঢাকা, ২৫ অক্টোবর ২০২৬: ছয় সময় ঠিক ক্রমে আছে', () {
      final DayPrayerTimes t = calculator.timesFor(dhaka, DateTime.utc(2026, 10, 25));
      final List<DateTime> times = t.entries.map((PrayerEntry e) => e.time).toList();

      expect(times.length, 6);
      for (int i = 1; i < times.length; i++) {
        expect(times[i].isAfter(times[i - 1]), isTrue, reason: 'ক্রম ভুল: $i');
      }
    });

    test('ঢাকা, ২৫ অক্টোবর: প্রতিটি সময় যুক্তিসঙ্গত ঘণ্টায় পড়ে', () {
      final DayPrayerTimes t = calculator.timesFor(dhaka, DateTime.utc(2026, 10, 25));

      expect(t.timeOf(PrayerKind.fajr).hour, inInclusiveRange(4, 5));
      expect(t.timeOf(PrayerKind.sunrise).hour, inInclusiveRange(5, 6));
      expect(t.timeOf(PrayerKind.dhuhr).hour, 11);
      expect(t.timeOf(PrayerKind.asr).hour, inInclusiveRange(15, 16));
      expect(t.timeOf(PrayerKind.maghrib).hour, 17);
      expect(t.timeOf(PrayerKind.isha).hour, inInclusiveRange(18, 19));
    });

    test('সব এলাকায় হিসাব চলে এবং ক্রম ঠিক থাকে', () {
      for (final District d in kDistricts) {
        final DayPrayerTimes t = calculator.timesFor(d, DateTime.utc(2026, 10, 25));
        expect(t.timeOf(PrayerKind.fajr).isBefore(t.timeOf(PrayerKind.isha)), isTrue,
            reason: d.nameBn);
      }
    });
  });

  group('পরবর্তী ওয়াক্ত', () {
    test('ভোর ৩টায় পরবর্তী ওয়াক্ত সেদিনের ফজর', () {
      final DateTime now = DateTime.utc(2026, 10, 25, 3, 0);
      final NextPrayer next = calculator.nextPrayer(dhaka, now);

      expect(next.kind, PrayerKind.fajr);
      expect(next.time.day, 25);
    });

    test('রাত ১০টায় পরবর্তী ওয়াক্ত পরদিনের ফজর', () {
      final DateTime now = DateTime.utc(2026, 10, 25, 22, 0);
      final NextPrayer next = calculator.nextPrayer(dhaka, now);

      expect(next.kind, PrayerKind.fajr);
      expect(next.time.day, 26);
    });

    test('দুপুর ১২টায় পরবর্তী ওয়াক্ত আসর (সূর্যোদয় নয়)', () {
      final DateTime now = DateTime.utc(2026, 10, 25, 12, 0);
      final NextPrayer next = calculator.nextPrayer(dhaka, now);

      expect(next.kind, PrayerKind.asr);
    });
  });

  group('বাংলা সংখ্যা ও সময়', () {
    test('toBnDigits', () {
      expect(toBnDigits('12:05'), '১২:০৫');
    });

    test('formatClock12', () {
      expect(formatClock12(DateTime.utc(2026, 1, 1, 4, 48)), '০৪:৪৮ এএম');
      expect(formatClock12(DateTime.utc(2026, 1, 1, 17, 15)), '০৫:১৫ পিএম');
      expect(formatClock12(DateTime.utc(2026, 1, 1, 0, 5)), '১২:০৫ এএম');
    });

    test('formatCountdown', () {
      expect(formatCountdown(const Duration(hours: 2, minutes: 15, seconds: 3)), '০২:১৫:০৩');
      expect(formatCountdown(const Duration(seconds: -5)), '০০:০০:০০');
    });
  });
}