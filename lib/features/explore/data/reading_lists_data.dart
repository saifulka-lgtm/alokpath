import 'package:alokpath/features/explore/domain/ref_topic.dart';

/// একটি সূরার [from] থেকে [to] পর্যন্ত আয়াতের চাবি ("সূরা:আয়াত")।
List<String> verseRange(int surah, int from, int to) => <String>[
      for (int i = from; i <= to; i++) '$surah:$i',
    ];

/// পাঠের তালিকা। নাম ও বাছাই সংকলকের; কোনো আলেম এখনো দেখেননি।
/// এখানে শুধু আয়াতের চাবি; কোনো ফজিলত বা ব্যাখ্যা রাখা হয় না।
final List<RefTopic> kReadingLists = <RefTopic>[
  RefTopic(
    id: 'fatiha',
    titleBn: 'সূরা ফাতিহা',
    verseKeys: verseRange(1, 1, 7),
  ),
  const RefTopic(
    id: 'kursi',
    titleBn: 'আয়াতুল কুরসি',
    verseKeys: <String>['2:255'],
  ),
  const RefTopic(
    id: 'baqarahend',
    titleBn: 'সূরা বাকারার শেষ দুই আয়াত',
    verseKeys: <String>['2:285', '2:286'],
  ),
  RefTopic(
    id: 'threequls',
    titleBn: 'তিন কুল (ইখলাস, ফালাক, নাস)',
    verseKeys: <String>[
      ...verseRange(112, 1, 4),
      ...verseRange(113, 1, 5),
      ...verseRange(114, 1, 6),
    ],
  ),
  RefTopic(
    id: 'asrkawthar',
    titleBn: 'সূরা আসর ও কাউসার',
    verseKeys: <String>[
      ...verseRange(103, 1, 3),
      ...verseRange(108, 1, 3),
    ],
  ),
  RefTopic(
    id: 'kahfstart',
    titleBn: 'সূরা কাহফের প্রথম ১০ আয়াত',
    verseKeys: verseRange(18, 1, 10),
  ),
  RefTopic(
    id: 'kahfend',
    titleBn: 'সূরা কাহফের শেষ ১০ আয়াত',
    verseKeys: verseRange(18, 101, 110),
  ),
  RefTopic(
    id: 'mulk',
    titleBn: 'সূরা মুলক',
    verseKeys: verseRange(67, 1, 30),
  ),
  const RefTopic(
    id: 'quranduas',
    titleBn: 'কুরআনের কিছু দুআ',
    verseKeys: <String>[
      '2:127',
      '2:201',
      '2:286',
      '3:8',
      '7:23',
      '14:40',
      '14:41',
      '18:10',
      '20:25',
      '20:26',
      '20:27',
      '20:28',
      '21:87',
      '23:118',
      '25:74',
    ],
  ),
];