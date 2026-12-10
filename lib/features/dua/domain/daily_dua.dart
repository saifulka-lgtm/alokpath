import 'package:alokpath/features/dua/data/dua_data.dart';
import 'package:alokpath/features/dua/data/dua_data_extra.dart';
import 'package:alokpath/features/dua/data/dua_data_more.dart';
import 'package:alokpath/features/dua/data/dua_data_ranges.dart';
import 'package:alokpath/features/dua/domain/dua.dart';

/// "আজকের দোয়া" বাছার তালিকা (কুরআনের দোয়া; ইস্তিগফারের আয়াত নয়)।
final List<Dua> kDailyDuaPool = <Dua>[
  ...kDuas,
  ...kMoreDuas,
  ...kRangeDuas,
  ...kExtraDuas,
];

/// ওই দিনের দোয়া। একই দিনে সবসময় একই; তালিকা শেষ হলে আবার প্রথম থেকে।
Dua dailyDua(DateTime date, [List<Dua>? pool]) {
  final List<Dua> list = pool ?? kDailyDuaPool;
  final int days = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(2024, 1, 1))
      .inDays;
  final int i = days < 0 ? 0 : days;
  return list[i % list.length];
}