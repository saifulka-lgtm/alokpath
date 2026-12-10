import 'package:alokpath/features/dua/domain/dua.dart';

/// কুরআনের দোয়ার তালিকা (শুধু রেফারেন্স)।
/// সতর্কতা: রেফারেন্স ও শিরোনাম স্মৃতি থেকে লেখা, আসল কুরআন-ডেটার সাথে
/// মেলানো হয়নি এবং কোনো আলেম পর্যালোচনা করেননি।
const List<Dua> kDuas = <Dua>[
  Dua(id: 'dunya-akhirah', titleBn: 'দুনিয়া ও আখিরাতের কল্যাণের দোয়া', verseKey: '2:201'),
  Dua(id: 'steadfast-heart', titleBn: 'হিদায়াতের পর অন্তর বাঁকা না করার দোয়া', verseKey: '3:8'),
  Dua(id: 'forgiveness-ease', titleBn: 'ভুল-ত্রুটি ক্ষমা ও বোঝা হালকা করার দোয়া', verseKey: '2:286', isPartOfVerse: true),
  Dua(id: 'repentance', titleBn: 'নিজের ওপর জুলুমের পর ক্ষমা চাওয়ার দোয়া', verseKey: '7:23'),
  Dua(id: 'parents', titleBn: 'পিতা-মাতার জন্য দোয়া', verseKey: '17:24', isPartOfVerse: true),
  Dua(id: 'knowledge', titleBn: 'জ্ঞান বৃদ্ধির দোয়া', verseKey: '20:114', isPartOfVerse: true),
  Dua(id: 'yunus', titleBn: 'বিপদ থেকে মুক্তির দোয়া (ইউনুস আ.)', verseKey: '21:87', isPartOfVerse: true),
  Dua(id: 'family', titleBn: 'পরিবার-পরিজনের জন্য দোয়া', verseKey: '25:74'),
];