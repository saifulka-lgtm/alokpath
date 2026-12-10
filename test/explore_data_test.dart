import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/explore/data/asma_ul_husna_data.dart';
import 'package:alokpath/features/explore/data/ayah_topics_data.dart';
import 'package:alokpath/features/explore/data/prophets_data.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';

void main() {
  void checkTopics(List<RefTopic> list) {
    expect(list.map((RefTopic t) => t.id).toSet().length, list.length);
    for (final RefTopic t in list) {
      expect(t.titleBn, isNotEmpty, reason: t.id);
      expect(t.verseKeys, isNotEmpty, reason: t.id);
      expect(t.verseKeys.toSet().length, t.verseKeys.length, reason: t.id);
      for (final String k in t.verseKeys) {
        expect(isValidVerseKey(k), isTrue, reason: '${t.id} $k');
        expect(int.parse(k.split(':').first), inInclusiveRange(1, 114));
      }
    }
  }

  test('বিষয়ভিত্তিক আয়াত: ১৩টি বিষয়, প্রতিটিতে অন্তত ৪টি আয়াত', () {
    expect(kAyahTopics.length, 13);
    checkTopics(kAyahTopics);
    for (final RefTopic t in kAyahTopics) {
      expect(t.verseKeys.length, greaterThanOrEqualTo(4), reason: t.id);
    }
  });

  test('নবীগণ: ২৫ জন, প্রত্যেকের ঠিক একটি আয়াত', () {
    expect(kProphets.length, 25);
    checkTopics(kProphets);
    for (final RefTopic t in kProphets) {
      expect(t.verseKeys.length, 1, reason: t.id);
    }
  });

  test('আল্লাহর নাম: ৯৯টি, ক্রম ১ থেকে ৯৯, কোনোটি ফাঁকা বা দ্বিতীয়বার নেই', () {
    expect(kAsmaUlHusna.length, 99);
    for (int i = 0; i < kAsmaUlHusna.length; i++) {
      final AllahName n = kAsmaUlHusna[i];
      expect(n.number, i + 1);
      expect(n.arabic, isNotEmpty, reason: '${n.number}');
      expect(n.translit, isNotEmpty, reason: '${n.number}');
      expect(n.meaning, isNotEmpty, reason: '${n.number}');
    }
    expect(kAsmaUlHusna.map((AllahName n) => n.arabic).toSet().length, 99);
  });
}