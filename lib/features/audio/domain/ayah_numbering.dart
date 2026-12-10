import 'package:alokpath/features/quran/domain/quran_models.dart';

/// অডিও-সেবা আয়াতকে ১ থেকে ৬২৩৬ নম্বরে চেনে। "সূরা:আয়াত" থেকে সেই নম্বর বের করে।
class AyahNumbering {
  AyahNumbering._(this._counts, this._offsets);

  static const int totalSurahs = 114;
  static const int totalAyahs = 6236;

  final List<int> _counts;
  final List<int> _offsets;

  /// ১১৪টি সূরার আয়াত-সংখ্যা সঠিক ও মোট ৬২৩৬ না হলে null।
  static AyahNumbering? fromCounts(List<int> counts) {
    if (counts.length != totalSurahs) return null;
    final List<int> offsets = <int>[];
    int sum = 0;
    for (final int c in counts) {
      if (c < 1) return null;
      offsets.add(sum);
      sum += c;
    }
    if (sum != totalAyahs) return null;
    return AyahNumbering._(List<int>.of(counts), offsets);
  }

  /// কুরআনের সূরা-তালিকা থেকে। ১ থেকে ১১৪ নম্বর পুরো না থাকলে null।
  static AyahNumbering? fromChapters(List<Chapter> chapters) {
    if (chapters.length != totalSurahs) return null;
    final List<Chapter> sorted = List<Chapter>.of(chapters)
      ..sort((Chapter a, Chapter b) => a.number.compareTo(b.number));
    for (int i = 0; i < sorted.length; i++) {
      if (sorted[i].number != i + 1) return null;
    }
    return fromCounts(<int>[for (final Chapter c in sorted) c.versesCount]);
  }

  /// "2:255" -> ২৬২। চেনা না গেলে null।
  int? globalNumber(String verseKey) {
    final List<String> p = verseKey.split(':');
    if (p.length != 2) return null;
    final int? surah = int.tryParse(p[0]);
    final int? ayah = int.tryParse(p[1]);
    if (surah == null || ayah == null) return null;
    if (surah < 1 || surah > totalSurahs) return null;
    if (ayah < 1 || ayah > _counts[surah - 1]) return null;
    return _offsets[surah - 1] + ayah;
  }
}

/// কোন কারী ও কত কিলোবিটে শোনা হবে।
const String kAudioEdition = 'ar.alafasy';
const int kAudioBitrate = 128;

/// একটি আয়াতের অডিও-ফাইলের ঠিকানা।
String ayahAudioUrl({
  required int number,
  String edition = kAudioEdition,
  int bitrate = kAudioBitrate,
}) {
  return 'https://cdn.islamic.network/quran/audio/$bitrate/$edition/$number.mp3';
}