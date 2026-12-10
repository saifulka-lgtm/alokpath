import 'package:flutter/services.dart';

import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/features/quran/data/tanzil_parser.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/search/domain/search_text.dart' show normalizeArabic;

typedef TextLoader = Future<String> Function(String path);

class _QuranData {
  _QuranData(this.chapters, this.byChapter);

  final List<Chapter> chapters;
  final Map<int, List<Verse>> byChapter;
}

/// অ্যাপের ভেতরের ফাইল (assets/quran/) থেকে পূর্ণ কুরআন পড়ে। ইন্টারনেট লাগে না।
class AssetQuranSource implements QuranSource {
  AssetQuranSource({
    TextLoader? loader,
    this.arabicPath = 'assets/quran/quran_ar.txt',
    this.translationPath = 'assets/quran/quran_bn.txt',
  }) : _loader = loader ?? rootBundle.loadString;

  final TextLoader _loader;
  final String arabicPath;
  final String translationPath;

  Future<_QuranData>? _data;

  Future<_QuranData> _load() => _data ??= _read();

  Future<_QuranData> _read() async {
    final Map<String, String> arabic = parseTanzil(await _loader(arabicPath));
    if (arabic.isEmpty) {
      throw const FormatException('আরবি ফাইলে কোনো আয়াত পাওয়া যায়নি');
    }
    final Map<String, String> bangla = parseTanzil(await _loader(translationPath));

    final List<List<int>> pairs = arabic.keys.map((String key) {
      final List<String> p = key.split(':');
      return <int>[int.parse(p[0]), int.parse(p[1])];
    }).toList()
      ..sort((List<int> a, List<int> b) {
        final int c = a[0].compareTo(b[0]);
        return c != 0 ? c : a[1].compareTo(b[1]);
      });

    final Map<int, List<Verse>> byChapter = <int, List<Verse>>{};
    for (final List<int> p in pairs) {
      final String key = '${p[0]}:${p[1]}';
      byChapter.putIfAbsent(p[0], () => <Verse>[]).add(
            Verse(key: key, arabic: arabic[key]!, translation: bangla[key] ?? ''),
          );
    }

    // সূরা ফাতিহার ১ম আয়াতই বিসমিল্লাহ। অন্য সূরার ১ম আয়াতের শুরুতে তা জোড়া থাকলে
    // আলাদা করে শিরোনামে নিই। মিলের জন্য হরকত ও চিহ্ন বাদ দিয়ে তুলনা করা হয়।
    final List<Verse>? fatiha = byChapter[1];
    final Verse? bismillah =
        (fatiha == null || fatiha.isEmpty) ? null : fatiha.first;
    final String bismillahNorm =
        bismillah == null ? '' : normalizeArabic(bismillah.arabic);
    final int bismillahWords =
        bismillahNorm.isEmpty ? 0 : bismillahNorm.split(' ').length;

    final List<int> numbers = byChapter.keys.toList()..sort();
    final List<Chapter> chapters = <Chapter>[];
    for (final int n in numbers) {
      final List<Verse> list = byChapter[n]!;
      Verse? header;

      if (bismillah != null && bismillahWords > 0 && n != 1 && n != 9) {
        final Verse first = list.first;
        final List<String> words = first.arabic.trim().split(RegExp(r'\s+'));
        if (first.number == 1 &&
            words.length > bismillahWords &&
            normalizeArabic(words.take(bismillahWords).join(' ')) == bismillahNorm) {
          list[0] = Verse(
            key: first.key,
            arabic: words.skip(bismillahWords).join(' '),
            translation: first.translation,
          );
          header = bismillah;
        }
      }

      chapters.add(
        Chapter(
          number: n,
          nameBn: n >= 1 && n <= kSurahNamesBn.length ? kSurahNamesBn[n - 1] : 'সূরা $n',
          versesCount: list.length,
          bismillah: header,
        ),
      );
    }
    return _QuranData(chapters, byChapter);
  }

  /// ফাইল ঠিকঠাক পড়া যায় কি না। না গেলে false (অ্যাপ তখন নমুনায় চলবে)।
  Future<bool> isAvailable() async {
    try {
      await _load();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<Chapter>> chapters() async => (await _load()).chapters;

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    return (await _load()).byChapter[chapterNumber] ?? <Verse>[];
  }
}