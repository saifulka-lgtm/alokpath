import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/search/domain/search_text.dart';

/// একটি ফল: সূরা, অথবা সূরার একটি আয়াত।
class SearchHit {
  const SearchHit.chapter(this.chapter) : verse = null;
  const SearchHit.verse(this.chapter, Verse this.verse);

  final Chapter chapter;

  /// সূরা-ফলে null।
  final Verse? verse;

  bool get isChapter => verse == null;
}

class SearchResult {
  const SearchResult(this.hits, {required this.total, this.approximate = false});

  /// true হলে হুবহু মেলেনি; কাছাকাছি শব্দের ফল দেখানো হচ্ছে।
  final bool approximate;

  /// দেখানোর তালিকা (সীমিত)।
  final List<SearchHit> hits;

  /// মোট কয়টি মিলেছে।
  final int total;

  bool get truncated => total > hits.length;

  static const SearchResult empty = SearchResult(<SearchHit>[], total: 0);
}

class _IndexedVerse {
  _IndexedVerse(this.chapter, this.verse)
      : arabicNorm = normalizeArabic(verse.arabic),
        translationNorm = normalizeBengali(verse.translation);

  final Chapter chapter;
  final Verse verse;
  final String arabicNorm;
  final String translationNorm;

  // কাছাকাছি মেলানোর রূপ: দরকার হলে তবেই বানানো হয়।
  late final String arabicFold = foldArabic(arabicNorm);
  late final String translationFold = foldBengali(translationNorm);
  late final List<String> arabicWords = tokensOf(arabicFold);
  late final List<String> translationWords = tokensOf(translationFold);
}

/// কুরআনের সব আয়াত স্বাভাবিক রূপে মেমরিতে রেখে দ্রুত খোঁজে।
class QuranSearchIndex {
  QuranSearchIndex._(this._chapters, this._verses);

  final List<Chapter> _chapters;
  final List<_IndexedVerse> _verses;

  // "২:২৫৫", "২ঃ২৫৫", "২.২৫৫", "২-২৫৫", "২/২৫৫" বা "২ ২৫৫"।
  static final RegExp _referencePattern =
      RegExp(r'^(\d{1,3})(?:\s*[:./\-]\s*|\s+)(\d{1,3})$');
  static final RegExp _numberPattern = RegExp(r'^\d{1,3}$');

  /// বাংলা কিবোর্ডে কোলনের জায়গায় বসা বিসর্গ (ঃ) ও চওড়া কোলন (：) কে সাধারণ কোলন করে।
  static String _asciiQuery(String input) {
    return toAsciiDigits(input).replaceAll(RegExp('[\u0983\uFF1A]'), ':');
  }

  /// উৎস থেকে সব সূরা ও আয়াত পড়ে তালিকা বানায়।
  static Future<QuranSearchIndex> build(QuranSource source) async {
    final List<Chapter> chapters = await source.chapters();
    final List<_IndexedVerse> verses = <_IndexedVerse>[];
    for (final Chapter c in chapters) {
      final List<Verse> list = await source.verses(c.number);
      for (final Verse v in list) {
        verses.add(_IndexedVerse(c, v));
      }
    }
    return QuranSearchIndex._(chapters, verses);
  }

  /// খোঁজে। প্রথম [limit]টি ফল দেয়, কিন্তু মোট সংখ্যাও জানায়।
  SearchResult search(String rawQuery, {int limit = 100}) {
    final String trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return SearchResult.empty;

    // আয়াত-নম্বর ("২:২৫৫") বা সূরা-নম্বর ("২")।
    final String ascii = _asciiQuery(trimmed);
    final RegExpMatch? ref = _referencePattern.firstMatch(ascii);
    if (ref != null) {
      final int chapterNumber = int.parse(ref.group(1)!);
      final int verseNumber = int.parse(ref.group(2)!);
      for (final _IndexedVerse iv in _verses) {
        if (iv.chapter.number == chapterNumber && iv.verse.number == verseNumber) {
          return SearchResult(<SearchHit>[SearchHit.verse(iv.chapter, iv.verse)], total: 1);
        }
      }
      return SearchResult.empty;
    }
    if (_numberPattern.hasMatch(ascii)) {
      final int chapterNumber = int.parse(ascii);
      for (final Chapter c in _chapters) {
        if (c.number == chapterNumber) {
          return SearchResult(<SearchHit>[SearchHit.chapter(c)], total: 1);
        }
      }
      return SearchResult.empty;
    }

    final List<SearchHit> all = <SearchHit>[];

    if (isArabicText(trimmed)) {
      final List<String> tokens = tokensOf(normalizeArabic(trimmed));
      for (final _IndexedVerse iv in _verses) {
        if (containsAllTokens(iv.arabicNorm, tokens)) {
          all.add(SearchHit.verse(iv.chapter, iv.verse));
        }
      }
    } else {
      final String normalized = normalizeBengali(trimmed);
      final String key = nameKey(normalized);
      if (key.isNotEmpty) {
        for (final Chapter c in _chapters) {
          if (nameKey(c.nameBn).contains(key)) {
            all.add(SearchHit.chapter(c));
          }
        }
      }
      final List<String> tokens = tokensOf(normalized);
      for (final _IndexedVerse iv in _verses) {
        if (containsAllTokens(iv.translationNorm, tokens)) {
          all.add(SearchHit.verse(iv.chapter, iv.verse));
        }
      }
    }

    if (all.isEmpty) return _nearSearch(trimmed, limit);

    return SearchResult(all.take(limit).toList(), total: all.length);
  }

  /// হুবহু কিছু না মিললে কাছাকাছি খোঁজে: আগে একই-উচ্চারণের অক্ষর এক ধরে, তারপর
  /// ১-২টি অক্ষরের ভুল সহ। সবগুলো শব্দ একই আয়াতে থাকতে হবে।
  SearchResult _nearSearch(String trimmed, int limit) {
    final bool arabic = isArabicText(trimmed);
    final String normalized =
        arabic ? normalizeArabic(trimmed) : normalizeBengali(trimmed);
    final String folded = arabic ? foldArabic(normalized) : foldBengali(normalized);
    final List<String> tokens = tokensOf(folded);
    if (tokens.isEmpty) return SearchResult.empty;

    final List<SearchHit> all = <SearchHit>[];

    // ধাপ ১: সমান-ধ্বনির অক্ষর এক করে মেলানো।
    if (!arabic) {
      final String key = nameKey(folded);
      if (key.isNotEmpty) {
        for (final Chapter c in _chapters) {
          if (foldBengali(nameKey(c.nameBn)).contains(key)) {
            all.add(SearchHit.chapter(c));
          }
        }
      }
    }
    for (final _IndexedVerse iv in _verses) {
      final String text = arabic ? iv.arabicFold : iv.translationFold;
      if (containsAllTokens(text, tokens)) {
        all.add(SearchHit.verse(iv.chapter, iv.verse));
      }
    }

    // ধাপ ২: তবুও না মিললে ছোট বানান-ভুল সহ।
    if (all.isEmpty) {
      for (final _IndexedVerse iv in _verses) {
        final List<String> words = arabic ? iv.arabicWords : iv.translationWords;
        bool every = true;
        for (final String t in tokens) {
          final int edits = allowedEdits(t);
          bool found = false;
          for (final String w in words) {
            if (w.contains(t) || (edits > 0 && withinEditDistance(t, w, edits))) {
              found = true;
              break;
            }
          }
          if (!found) {
            every = false;
            break;
          }
        }
        if (every) all.add(SearchHit.verse(iv.chapter, iv.verse));
      }
    }

    if (all.isEmpty) return SearchResult.empty;
    return SearchResult(all.take(limit).toList(), total: all.length, approximate: true);
  }
}