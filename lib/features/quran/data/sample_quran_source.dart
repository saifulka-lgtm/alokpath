import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';

/// নমুনা-তথ্য। এটি আসল কুরআন নয়, শুধু রিডার পরীক্ষার জন্য।
/// আরবির জায়গায় সাধারণ "পরীক্ষামূলক লেখা" বসানো আছে।
class SampleQuranSource implements QuranSource {
  const SampleQuranSource();

  static const List<Chapter> _chapters = <Chapter>[
    Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
    Chapter(number: 112, nameBn: 'আল-ইখলাস', versesCount: 4),
  ];

  @override
  Future<List<Chapter>> chapters() async => _chapters;

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    final Iterable<Chapter> match =
        _chapters.where((Chapter c) => c.number == chapterNumber);
    if (match.isEmpty) return <Verse>[];

    final Chapter chapter = match.first;
    return List<Verse>.generate(
      chapter.versesCount,
      (int i) => Verse(
        key: '$chapterNumber:${i + 1}',
        arabic: 'نص تجريبي',
        translation: 'নমুনা অনুবাদ (আসল কুরআন নয়)',
      ),
    );
  }
}