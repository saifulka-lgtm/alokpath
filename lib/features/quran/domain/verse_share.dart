import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/app_strings.dart';

/// যেমন "সূরা আল-বাকারা, আয়াত ২৫৫"।
String verseReferenceBn(String chapterName, Verse verse) {
  return '${AppStrings.surah} $chapterName, '
      '${AppStrings.ayah} ${toBnDigits('${verse.number}')}';
}

/// কপি করার লেখা: আরবি, অনুবাদ, সূত্র।
String formatVerseForCopy({required Verse verse, required String chapterName}) {
  final String ref =
      '${verseReferenceBn(chapterName, verse)} (${toBnDigits(verse.key)})';
  return '${verse.arabic}\n\n${verse.translation}\n\n— $ref';
}