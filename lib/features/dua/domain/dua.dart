import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/quran/data/surah_names.dart';
import 'package:alokpath/l10n/app_strings.dart';

/// পর্যালোচনার অবস্থা। reviewed দেওয়া যাবে শুধু তখন, যখন কোনো আলেম
/// লিখিতভাবে দেখে দিয়েছেন এবং তাঁর ভূমিকা ও তারিখ ডেটায় লেখা আছে।
enum ReviewStatus { notReviewed, reviewed }

/// কুরআনের একটি দোয়া। এখানে আরবি বা অনুবাদ রাখা হয় না; শুধু আয়াতের
/// রেফারেন্স। পাঠ আসে কুরআন-উৎস থেকে।
class Dua {
  const Dua({
    required this.id,
    required this.titleBn,
    required this.verseKey,
    this.endVerseNumber,
    this.isPartOfVerse = false,
    this.reviewStatus = ReviewStatus.notReviewed,
  });

  final String id;
  final String titleBn;

  /// "সূরা:আয়াত", যেমন "2:201"। একাধিক আয়াত হলে এটি প্রথম আয়াত।
  final String verseKey;

  /// একাধিক আয়াতের দোয়ায় শেষ আয়াতের নম্বর (একই সূরায়)। একটি আয়াত হলে null।
  final int? endVerseNumber;

  /// দোয়াটি যদি পুরো আয়াত না হয়ে আয়াতের অংশ হয়।
  final bool isPartOfVerse;

  final ReviewStatus reviewStatus;

  int get chapterNumber => int.parse(verseKey.split(':').first);
  int get verseNumber => int.parse(verseKey.split(':').last);

  bool get isRange => endVerseNumber != null && endVerseNumber! > verseNumber;

  /// দোয়ার সব আয়াতের কী, যেমন ["20:25", "20:26", ...]।
  List<String> get verseKeys {
    final int last = isRange ? endVerseNumber! : verseNumber;
    return <String>[
      for (int n = verseNumber; n <= last; n++) '$chapterNumber:$n',
    ];
  }

  /// সূরার বাংলা নাম; সংখ্যা ১–১১৪ এর বাইরে হলে null।
  String? get surahNameBn {
    final int n = chapterNumber;
    if (n < 1 || n > kSurahNamesBn.length) return null;
    return kSurahNamesBn[n - 1];
  }

  /// যেমন "সূরা আল-বাকারা (২), আয়াত ২০১" বা "সূরা ত্ব-হা (২০), আয়াত ২৫–২৮"।
  String get referenceBn {
    final String start = toBnDigits('$verseNumber');
    final String verses =
        isRange ? '$start–${toBnDigits('$endVerseNumber')}' : start;
    final String number = toBnDigits('$chapterNumber');
    final String? name = surahNameBn;
    final String surahPart = name == null
        ? '${AppStrings.surah} $number'
        : '${AppStrings.surah} $name ($number)';
    return '$surahPart, ${AppStrings.ayah} $verses';
  }
}