import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/dua/data/dua_data.dart';
import 'package:alokpath/features/dua/data/dua_data_extra.dart';
import 'package:alokpath/features/dua/data/dua_data_more.dart';
import 'package:alokpath/features/dua/data/dua_data_ranges.dart';
import 'package:alokpath/features/dua/data/istighfar_data.dart';
import 'package:alokpath/features/dua/domain/dua.dart';

void main() {
  final List<Dua> old = <Dua>[
    ...kDuas,
    ...kMoreDuas,
    ...kRangeDuas,
    ...kIstighfar,
  ];
  final List<Dua> all = <Dua>[...old, ...kExtraDuas];

  test('অতিরিক্ত দোয়া: সংখ্যা, আইডি অনন্য, সবই "যাচাই বাকি"', () {
    expect(kExtraDuas.length, 23);
    final Set<String> ids = all.map((Dua d) => d.id).toSet();
    expect(ids.length, all.length);
    for (final Dua d in kExtraDuas) {
      expect(d.reviewStatus, ReviewStatus.notReviewed, reason: d.id);
      expect(d.titleBn.trim(), isNotEmpty, reason: d.id);
    }
  });

  test('নতুন দোয়ার শুরুর আয়াত আগের তালিকার সাথে মেলে না', () {
    final Set<String> oldKeys = old.map((Dua d) => d.verseKey).toSet();
    for (final Dua d in kExtraDuas) {
      expect(oldKeys.contains(d.verseKey), isFalse, reason: d.id);
    }
  });

  test('সব দোয়ার আয়াত-কী বৈধ এবং আসল কুরআন-ফাইলে আছে', () {
    final Set<String> keys = <String>{};
    for (final String line in File('assets/quran/quran_ar.txt').readAsLinesSync()) {
      final List<String> p = line.split('|');
      if (p.length >= 3) keys.add('${p[0]}:${p[1]}');
    }
    expect(keys.length, 6236);

    for (final Dua d in all) {
      for (final String k in d.verseKeys) {
        expect(isValidVerseKey(k), isTrue, reason: '${d.id} $k');
        expect(keys.contains(k), isTrue, reason: '${d.id} $k');
      }
    }
  });
}