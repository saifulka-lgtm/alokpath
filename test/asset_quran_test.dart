import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/quran/data/asset_quran_source.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/data/tanzil_parser.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';

// পরীক্ষার নকল লেখা (কুরআনের লেখা নয়)।
const String _ar = '\uFEFF2|1|CCC\n1|2|BBB\n1|1|AAA\n# মন্তব্য\n\nভুল লাইন\n';
const String _bn = '1|1|প্রথম\n1|2|দ্বিতীয়\n';

Future<String> _fakeLoader(String path) async {
  if (path.endsWith('ar.txt')) return _ar;
  if (path.endsWith('bn.txt')) return _bn;
  throw StateError('ফাইল নেই');
}

void main() {
  group('parseTanzil', () {
    test('লাইন পড়ে, মন্তব্য ও ভুল লাইন বাদ দেয়', () {
      final Map<String, String> m = parseTanzil(_ar);
      expect(m.length, 3);
      expect(m['1:1'], 'AAA');
      expect(m['2:1'], 'CCC');
    });

    test('লেখার ভেতরের "|" থাকলেও লেখা অক্ষত', () {
      expect(parseTanzil('1|1|a|b')['1:1'], 'a|b');
    });

    test('ফাঁকা ফাইলে ফাঁকা মানচিত্র', () {
      expect(parseTanzil(''), isEmpty);
    });
  });

  group('AssetQuranSource', () {
    test('সূরা ও আয়াত ক্রমানুসারে সাজায়, আয়াত-সংখ্যা গোনে', () async {
      final AssetQuranSource s = AssetQuranSource(loader: _fakeLoader);
      final List<Chapter> chapters = await s.chapters();

      expect(chapters.map((Chapter c) => c.number), <int>[1, 2]);
      expect(chapters.first.versesCount, 2);
      expect(chapters.first.nameBn, 'আল-ফাতিহা');
      expect(chapters.last.nameBn, 'আল-বাকারা');

      final List<Verse> v = await s.verses(1);
      expect(v.map((Verse x) => x.key), <String>['1:1', '1:2']);
      expect(v.first.arabic, 'AAA');
      expect(v.first.translation, 'প্রথম');
    });

    test('অনুবাদ না থাকলে খালি লেখা', () async {
      final AssetQuranSource s = AssetQuranSource(loader: _fakeLoader);
      final List<Verse> v = await s.verses(2);
      expect(v.single.translation, '');
    });

    test('অজানা সূরায় খালি তালিকা', () async {
      final AssetQuranSource s = AssetQuranSource(loader: _fakeLoader);
      expect(await s.verses(99), isEmpty);
    });

    test('ফাইল না পেলে isAvailable false', () async {
      final AssetQuranSource s = AssetQuranSource(
        loader: (String path) async => throw StateError('নেই'),
      );
      expect(await s.isAvailable(), isFalse);
    });

    test('আরবি ফাইল ফাঁকা হলে isAvailable false', () async {
      final AssetQuranSource s = AssetQuranSource(
        loader: (String path) async => '# শুধু মন্তব্য',
      );
      expect(await s.isAvailable(), isFalse);
    });
  });

  test('সূরার নামের তালিকায় ঠিক ১১৪টি, কোনোটি ফাঁকা নয়', () {
    expect(kSurahNamesBn.length, 114);
    expect(kSurahNamesBn.every((String n) => n.trim().isNotEmpty), isTrue);
    expect(kSurahNamesBn[111], 'আল-ইখলাস');
  });
}