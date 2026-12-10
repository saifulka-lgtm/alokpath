import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/search/domain/quran_search_index.dart';

class _MiniSource implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => const <Chapter>[
        Chapter(number: 2, nameBn: 'আল-বাকারা', versesCount: 2),
      ];

  @override
  Future<List<Verse>> verses(int chapterNumber) async => const <Verse>[
        Verse(key: '2:254', arabic: 'AAA', translation: 'এক'),
        Verse(key: '2:255', arabic: 'BBB', translation: 'দুই'),
      ];
}

void main() {
  late QuranSearchIndex index;

  setUp(() async {
    index = await QuranSearchIndex.build(_MiniSource());
  });

  test('আয়াত-নম্বর নানা চিহ্নে লিখলে একই আয়াত আসে', () {
    for (final String q in <String>[
      '২:২৫৫', // সাধারণ কোলন
      '২ঃ২৫৫', // বাংলা বিসর্গ
      '২：২৫৫', // চওড়া কোলন
      '2:255',
      '২.২৫৫',
      '২-২৫৫',
      '২/২৫৫',
      '২ ২৫৫',
      ' ২ : ২৫৫ ',
    ]) {
      final SearchResult r = index.search(q);
      expect(r.total, 1, reason: q);
      expect(r.hits.first.verse?.key, '2:255', reason: q);
    }
  });

  test('শুধু সূরা-নম্বর সূরাই দেয়', () {
    final SearchResult r = index.search('২');
    expect(r.total, 1);
    expect(r.hits.first.isChapter, isTrue);
  });

  test('না-থাকা আয়াতে কিছু নয়', () {
    expect(index.search('২ঃ৩০০').total, 0);
  });
}