import 'package:alokpath/features/dua/domain/dua.dart';

/// একাধিক আয়াত জুড়ে থাকা কুরআনের দোয়া (শুধু রেফারেন্স)।
/// আয়াতগুলো আসল Tanzil ডেটায় মিলিয়ে দেখা হয়েছে।
/// শিরোনাম খসড়া; কোনো আলেম এখনো পর্যালোচনা করেননি।
const List<Dua> kRangeDuas = <Dua>[
  Dua(
    id: 'musa-ease',
    titleBn: 'বক্ষ প্রশস্ত ও কাজ সহজ করার দোয়া (মুসা আ.)',
    verseKey: '20:25',
    endVerseNumber: 28,
    isPartOfVerse: true,
  ),
  Dua(
    id: 'refuge-shaytan',
    titleBn: 'শয়তানের কুমন্ত্রণা থেকে আশ্রয়ের দোয়া',
    verseKey: '23:97',
    endVerseNumber: 98,
    isPartOfVerse: true,
  ),
];