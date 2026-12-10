import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/hijri/domain/bangla_calendar.dart';
import 'package:alokpath/l10n/hijri_strings.dart';

void main() {
  BanglaDate b(int y, int m, int d) => banglaFromGregorian(DateTime.utc(y, m, d));

  test('নববর্ষ: ১৪ এপ্রিল = ১ বৈশাখ; আগের দিন = ৩০ চৈত্র', () {
    expect(b(2026, 4, 14), const BanglaDate(1433, 1, 1));
    expect(b(2026, 4, 13), const BanglaDate(1432, 12, 30));
  });

  test('মাসের শুরুর তারিখ সরকারি তালিকার সাথে মেলে', () {
    expect(b(2026, 5, 15), const BanglaDate(1433, 2, 1)); // জ্যৈষ্ঠ
    expect(b(2026, 6, 15), const BanglaDate(1433, 3, 1)); // আষাঢ়
    expect(b(2026, 7, 16), const BanglaDate(1433, 4, 1)); // শ্রাবণ
    expect(b(2026, 8, 16), const BanglaDate(1433, 5, 1)); // ভাদ্র
    expect(b(2026, 9, 16), const BanglaDate(1433, 6, 1)); // আশ্বিন
    expect(b(2026, 10, 17), const BanglaDate(1433, 7, 1)); // কার্তিক
    expect(b(2026, 11, 16), const BanglaDate(1433, 8, 1)); // অগ্রহায়ণ
    expect(b(2026, 12, 16), const BanglaDate(1433, 9, 1)); // পৌষ
    expect(b(2027, 1, 15), const BanglaDate(1433, 10, 1)); // মাঘ
    expect(b(2027, 2, 14), const BanglaDate(1433, 11, 1)); // ফাল্গুন
    expect(b(2027, 3, 15), const BanglaDate(1433, 12, 1)); // চৈত্র
  });

  test('লিপ ইয়ারে ফাল্গুন ৩০ দিন; ২৯ ফেব্রুয়ারি = ১৬ ফাল্গুন', () {
    expect(b(2028, 2, 29), const BanglaDate(1434, 11, 16));
    expect(b(2028, 3, 14), const BanglaDate(1434, 11, 30));
    expect(b(2028, 3, 15), const BanglaDate(1434, 12, 1));
    // লিপ নয় এমন বছরে ফাল্গুন ২৯ দিনে শেষ।
    expect(b(2027, 3, 14), const BanglaDate(1433, 11, 29));
  });

  test('আজকের তারিখ (৪ ডিসেম্বর ২০২৬) = ১৯ অগ্রহায়ণ ১৪৩৩', () {
    expect(b(2026, 12, 4), const BanglaDate(1433, 8, 19));
    expect(HijriStrings.banglaMonths.length, 12);
  });
}
