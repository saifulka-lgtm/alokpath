// "আজকের আয়াত": প্রতিদিনের জন্য আয়াত বাছাই।

/// দেখানোর জন্য বাছা আয়াত ("সূরা:আয়াত")। ঘুরে ঘুরে আসে।
/// সতর্কতা: তালিকাটি স্মৃতি থেকে লেখা; কোনো আলেম এখনো দেখেননি।
const List<String> kDailyAyahKeys = <String>[
  '2:152',
  '2:153',
  '2:186',
  '2:216',
  '2:255',
  '2:286',
  '3:139',
  '3:159',
  '3:200',
  '5:2',
  '13:28',
  '14:7',
  '16:90',
  '17:23',
  '31:17',
  '39:53',
  '49:10',
  '49:13',
  '65:3',
  '93:3',
  '94:5',
  '94:6',
];

/// ওই দিনের আয়াতের চাবি। একই দিনে সবসময় একই আয়াত।
String dailyAyahKey(DateTime date) {
  final int days = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(2024, 1, 1))
      .inDays;
  final int i = days < 0 ? 0 : days;
  return kDailyAyahKeys[i % kDailyAyahKeys.length];
}