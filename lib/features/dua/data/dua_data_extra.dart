import 'package:alokpath/features/dua/domain/dua.dart';

/// কুরআনের আরও দোয়া (শুধু রেফারেন্স)।
/// প্রতিটি আয়াতের আরবি পাঠ আসল Tanzil-ডেটায় পড়ে মিলিয়ে দেখা হয়েছে।
/// শিরোনামগুলো খসড়া; কোনো আলেম এখনো পর্যালোচনা করেননি।
const List<Dua> kExtraDuas = <Dua>[
  Dua(
    id: 'guide-straight',
    titleBn: 'সরল পথে চলার দোয়া (সূরা ফাতিহা)',
    verseKey: '1:6',
    endVerseNumber: 7,
  ),
  Dua(id: 'safe-bounty', titleBn: 'নিরাপদ শহর ও রিজিকের দোয়া (ইবরাহিম আ.)', verseKey: '2:126', isPartOfVerse: true),
  Dua(id: 'believe-gather', titleBn: 'কিয়ামতের দিনের প্রতি বিশ্বাস প্রকাশের দোয়া', verseKey: '3:9'),
  Dua(id: 'accept-follow', titleBn: 'ঈমান ও রাসূলের অনুসরণের স্বীকৃতির দোয়া', verseKey: '3:53'),
  Dua(id: 'isa-provision', titleBn: 'রিজিক চেয়ে দোয়া (ঈসা আ.)', verseKey: '5:114', isPartOfVerse: true),
  Dua(id: 'not-with-wrongdoers', titleBn: 'জালিমদের সাথে না রাখার দোয়া', verseKey: '7:47', isPartOfVerse: true),
  Dua(id: 'open-with-truth', titleBn: 'সত্য দিয়ে ফয়সালা চাওয়ার দোয়া', verseKey: '7:89', isPartOfVerse: true),
  Dua(id: 'musa-brother', titleBn: 'নিজের ও ভাইয়ের জন্য ক্ষমা ও রহমতের দোয়া (মুসা আ.)', verseKey: '7:151', isPartOfVerse: true),
  Dua(id: 'allah-sufficient', titleBn: 'আল্লাহর ওপর ভরসার বাক্য', verseKey: '9:129', isPartOfVerse: true),
  Dua(id: 'rescue-disbelievers', titleBn: 'কাফির সম্প্রদায় থেকে রহমতে মুক্তির দোয়া', verseKey: '10:86'),
  Dua(id: 'yusuf-protect', titleBn: 'গুনাহর প্ররোচনা থেকে রক্ষার দোয়া (ইউসুফ আ.)', verseKey: '12:33', isPartOfVerse: true),
  Dua(id: 'nuh-refuge', titleBn: 'অজানা বিষয় চাওয়া থেকে আশ্রয় ও ক্ষমার দোয়া (নুহ আ.)', verseKey: '11:47', isPartOfVerse: true),
  Dua(id: 'zakariya-alone', titleBn: 'একা না রাখার দোয়া (যাকারিয়া আ.)', verseKey: '21:89', isPartOfVerse: true),
  Dua(id: 'blessed-landing', titleBn: 'বরকতময় স্থানে অবতরণের দোয়া', verseKey: '23:29', isPartOfVerse: true),
  Dua(
    id: 'not-among-wrongdoers',
    titleBn: 'জালিমদের মধ্যে না রাখার দোয়া',
    verseKey: '23:93',
    endVerseNumber: 94,
  ),
  Dua(
    id: 'ibrahim-wisdom',
    titleBn: 'জ্ঞান, সুনাম ও জান্নাতের দোয়া (ইবরাহিম আ.)',
    verseKey: '26:83',
    endVerseNumber: 85,
  ),
  Dua(id: 'musa-rescue', titleBn: 'জালিম সম্প্রদায় থেকে মুক্তির দোয়া (মুসা আ.)', verseKey: '28:21', isPartOfVerse: true),
  Dua(id: 'lut-help', titleBn: 'ফাসাদকারীদের বিরুদ্ধে সাহায্যের দোয়া (লূত আ.)', verseKey: '29:30', isPartOfVerse: true),
  Dua(id: 'righteous-child', titleBn: 'সৎ সন্তান চাওয়ার দোয়া (ইবরাহিম আ.)', verseKey: '37:100'),
  Dua(id: 'remove-punishment', titleBn: 'আযাব দূর করার দোয়া', verseKey: '44:12', isPartOfVerse: true),
  Dua(id: 'nuh-helpless', titleBn: 'অসহায়ত্বে সাহায্য চাওয়ার দোয়া (নুহ আ.)', verseKey: '54:10', isPartOfVerse: true),
  Dua(id: 'ibrahim-trust', titleBn: 'ভরসা, ফিরে আসা ও প্রত্যাবর্তনের দোয়া', verseKey: '60:4', isPartOfVerse: true),
  Dua(id: 'asiya-house', titleBn: 'জান্নাতে ঘর চাওয়ার দোয়া (ফিরআউনের স্ত্রী)', verseKey: '66:11', isPartOfVerse: true),
];