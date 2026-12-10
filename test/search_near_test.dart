import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/search/domain/quran_search_index.dart';
import 'package:alokpath/features/search/domain/search_text.dart';

// পরীক্ষার জন্য বানানো আরবি শব্দ (কুরআনের লেখা নয়): علم, نور, كتاب।
const String _ilm = '\u0639\u0644\u0645';
const String _nur = '\u0646\u0648\u0631';
const String _kitab = '\u0643\u062A\u0627\u0628';
// نور-এর সাথে একটি বাড়তি র: نورر।
const String _nurExtra = '\u0646\u0648\u0631\u0631';

class _Source implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => const <Chapter>[
        Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 3),
        Chapter(number: 2, nameBn: 'আল-বাকারা', versesCount: 2),
      ];

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    if (chapterNumber == 1) {
      return const <Verse>[
        Verse(key: '1:1', arabic: '$_ilm $_nur', translation: 'জ্ঞান আলো'),
        Verse(key: '1:2', arabic: _kitab, translation: 'প্রশংসা ও কৃতজ্ঞতা'),
        Verse(key: '1:3', arabic: _kitab, translation: 'বই পড়ো'),
      ];
    }
    return const <Verse>[
      Verse(key: '2:1', arabic: _ilm, translation: 'জ্ঞান ও আলো একসাথে'),
      Verse(key: '2:2', arabic: _nur, translation: 'বড় আলো'),
    ];
  }
}

void main() {
  late QuranSearchIndex index;

  setUp(() async {
    index = await QuranSearchIndex.build(_Source());
  });

  group('কাছাকাছি মেলানোর ফাংশন', () {
    test('foldBengali: ণ/ন, শ/ষ/স, ী/ি এক', () {
      expect(foldBengali('জ্ঞাণ'), foldBengali('জ্ঞান'));
      expect(foldBengali('শান্তি'), foldBengali('সান্তী'));
    });

    test('withinEditDistance', () {
      expect(withinEditDistance('আলু', 'আলো', 1), isTrue);
      expect(withinEditDistance('আলো', 'আলো', 0), isTrue);
      expect(withinEditDistance('আলো', 'জ্ঞান', 1), isFalse);
      expect(withinEditDistance('abc', 'abcde', 1), isFalse);
    });

    test('allowedEdits: ছোট শব্দে কম', () {
      expect(allowedEdits('আ'), 0);
      expect(allowedEdits('আলো'), 1);
      expect(allowedEdits('কৃতজ্ঞতাময়'), 2);
    });
  });

  group('কাছাকাছি খোঁজা', () {
    test('হুবহু মিললে কাছাকাছি-চিহ্ন নেই', () {
      final SearchResult r = index.search('আলো');
      expect(r.total, 3);
      expect(r.approximate, isFalse);
    });

    test('ণ/ন ভুল লিখলেও মেলে', () {
      final SearchResult r = index.search('জ্ঞাণ');
      expect(r.total, 2);
      expect(r.approximate, isTrue);
    });

    test('এক অক্ষর ভুল (আলু → আলো) হলেও মেলে', () {
      final SearchResult r = index.search('আলু');
      expect(r.total, 3);
      expect(r.approximate, isTrue);
    });

    test('আরবিতে একটি বাড়তি অক্ষর থাকলেও মেলে', () {
      final SearchResult r = index.search(_nurExtra);
      expect(r.total, 2);
      expect(r.approximate, isTrue);
    });

    test('একাধিক শব্দে সবগুলো একই আয়াতে লাগে', () {
      expect(index.search('জ্ঞান কৃতজ্ঞতা').total, 0);
      expect(index.search('জ্ঞাণ আলু').total, 2);
    });

    test('একেবারে অমিল লেখায় কিছু নেই', () {
      expect(index.search('zzzz').total, 0);
      expect(index.search('ধধধধধ').total, 0);
    });
  });
}
