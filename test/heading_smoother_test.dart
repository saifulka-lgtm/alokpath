import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/qibla/domain/heading_smoother.dart';

void main() {
  test('প্রথম পাঠ হুবহু ফেরত আসে', () {
    expect(smoothHeading(null, 123.4), 123.4);
  });

  test('আলফা ০ হলে আগের মান, ১ হলে নতুন মান', () {
    expect(smoothHeading(100, 200, alpha: 0), closeTo(100, 1e-9));
    expect(smoothHeading(100, 200, alpha: 1), closeTo(200, 1e-9));
  });

  test('মাঝামাঝি আলফায় আংশিক এগোয়', () {
    expect(smoothHeading(100, 140, alpha: 0.25), closeTo(110, 1e-9));
  });

  test('০/৩৬০ সীমা পার হলে ছোট পথে ঘোরে', () {
    // ৩৫০° থেকে ১০° = ২০° পথ; অর্ধেক গেলে ০°।
    expect(smoothHeading(350, 10, alpha: 0.5), closeTo(0, 1e-9));
    // উল্টো দিকেও।
    expect(smoothHeading(10, 350, alpha: 0.5), closeTo(0, 1e-9));
  });

  test('ফল সবসময় ০ থেকে ৩৬০-এর কম', () {
    for (double p = 0; p < 360; p += 37) {
      for (double n = 0; n < 360; n += 41) {
        final double r = smoothHeading(p, n);
        expect(r >= 0 && r < 360, isTrue, reason: '$p -> $n = $r');
      }
    }
  });
}
