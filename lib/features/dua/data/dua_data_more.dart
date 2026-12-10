import 'package:alokpath/features/dua/domain/dua.dart';

/// কুরআনের আরও দোয়া (শুধু আয়াতের রেফারেন্স)।
/// আয়াতের অস্তিত্ব আসল Tanzil ডেটায় মিলিয়ে দেখা হয়েছে (টেস্টে যাচাই হয়)।
/// শিরোনামগুলো খসড়া; কোনো আলেম এখনো পর্যালোচনা করেননি।
const List<Dua> kMoreDuas = <Dua>[
  Dua(id: 'ibrahim-accept', titleBn: 'আমল কবুলের দোয়া (ইবরাহিম ও ইসমাইল আ.)', verseKey: '2:127', isPartOfVerse: true),
  Dua(id: 'submit-tawba', titleBn: 'আত্মসমর্পণ ও তওবা কবুলের দোয়া', verseKey: '2:128', isPartOfVerse: true),
  Dua(id: 'patience-victory', titleBn: 'ধৈর্য, দৃঢ়তা ও সাহায্যের দোয়া', verseKey: '2:250', isPartOfVerse: true),
  Dua(id: 'sins-fire', titleBn: 'গুনাহ মাফ ও আগুন থেকে রক্ষার দোয়া', verseKey: '3:16'),
  Dua(id: 'pious-child', titleBn: 'সৎ সন্তান চাওয়ার দোয়া (যাকারিয়া আ.)', verseKey: '3:38', isPartOfVerse: true),
  Dua(id: 'firm-feet', titleBn: 'ভুল ক্ষমা ও অবিচল থাকার দোয়া', verseKey: '3:147', isPartOfVerse: true),
  Dua(id: 'protect-fire', titleBn: 'আগুনের শাস্তি থেকে রক্ষার দোয়া', verseKey: '3:191', isPartOfVerse: true),
  Dua(id: 'forgive-righteous', titleBn: 'গুনাহ মাফ ও নেককারদের সাথে মৃত্যুর দোয়া', verseKey: '3:193'),
  Dua(id: 'keep-promise', titleBn: 'প্রতিশ্রুতি অনুযায়ী দান ও লাঞ্ছনা থেকে রক্ষার দোয়া', verseKey: '3:194'),
  Dua(id: 'patience-die-muslim', titleBn: 'ধৈর্য ও মুসলিম অবস্থায় মৃত্যুর দোয়া', verseKey: '7:126', isPartOfVerse: true),
  Dua(id: 'not-trial-wrongdoers', titleBn: 'জালিমদের পরীক্ষার পাত্র না হওয়ার দোয়া', verseKey: '10:85', isPartOfVerse: true),
  Dua(id: 'safe-land', titleBn: 'নিরাপদ শহর ও শিরক থেকে বাঁচার দোয়া (ইবরাহিম আ.)', verseKey: '14:35', isPartOfVerse: true),
  Dua(id: 'establish-prayer', titleBn: 'নামাজ কায়েম রাখার দোয়া', verseKey: '14:40', isPartOfVerse: true),
  Dua(id: 'forgive-parents-believers', titleBn: 'নিজের, পিতা-মাতা ও মুমিনদের ক্ষমার দোয়া (ইবরাহিম আ.)', verseKey: '14:41'),
  Dua(id: 'truthful-entry', titleBn: 'সত্যের সাথে প্রবেশ ও বের হওয়ার দোয়া', verseKey: '17:80', isPartOfVerse: true),
  Dua(id: 'cave-people', titleBn: 'রহমত ও সঠিক পথের দোয়া (গুহাবাসীদের)', verseKey: '18:10', isPartOfVerse: true),
  Dua(id: 'ayyub', titleBn: 'কষ্ট থেকে মুক্তির দোয়া (আইয়ুব আ.)', verseKey: '21:83', isPartOfVerse: true),
  Dua(id: 'believe-forgive', titleBn: 'ঈমান এনে ক্ষমা ও রহমত চাওয়ার দোয়া', verseKey: '23:109', isPartOfVerse: true),
  Dua(id: 'forgive-mercy', titleBn: 'ক্ষমা ও দয়া চাওয়ার দোয়া', verseKey: '23:118'),
  Dua(id: 'hell-punishment', titleBn: 'জাহান্নামের শাস্তি থেকে বাঁচার দোয়া', verseKey: '25:65', isPartOfVerse: true),
  Dua(id: 'sulaiman-gratitude', titleBn: 'নিয়ামতের শুকরিয়া ও সৎকর্মের দোয়া (সুলাইমান আ.)', verseKey: '27:19', isPartOfVerse: true),
  Dua(id: 'musa-forgive', titleBn: 'ভুলের পর ক্ষমা চাওয়ার দোয়া (মুসা আ.)', verseKey: '28:16', isPartOfVerse: true),
  Dua(id: 'musa-need', titleBn: 'কল্যাণের প্রয়োজনে দোয়া (মুসা আ.)', verseKey: '28:24', isPartOfVerse: true),
  Dua(id: 'gratitude-offspring', titleBn: 'শুকরিয়া ও সন্তানের জন্য দোয়া', verseKey: '46:15', isPartOfVerse: true),
  Dua(id: 'forgive-predecessors', titleBn: 'পূর্ববর্তী মুমিনদের জন্য ক্ষমার দোয়া', verseKey: '59:10', isPartOfVerse: true),
  Dua(id: 'not-trial-disbelievers', titleBn: 'কাফিরদের পরীক্ষার পাত্র না হওয়া ও ক্ষমার দোয়া', verseKey: '60:5', isPartOfVerse: true),
  Dua(id: 'nuh-forgive', titleBn: 'নিজের, পিতা-মাতা ও মুমিনদের ক্ষমার দোয়া (নুহ আ.)', verseKey: '71:28', isPartOfVerse: true),
  Dua(id: 'yusuf-die-muslim', titleBn: 'মুসলিম অবস্থায় মৃত্যুর দোয়া (ইউসুফ আ.)', verseKey: '12:101', isPartOfVerse: true),
];