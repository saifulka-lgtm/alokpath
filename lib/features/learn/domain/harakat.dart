/// একটি হরকত-চিহ্ন।
class Harakah {
  const Harakah({
    required this.id,
    required this.mark,
    required this.nameBn,
    required this.shapeBn,
    required this.soundBn,
  });

  final String id;

  /// মূল চিহ্ন (যুক্ত-চিহ্ন, কোড-পয়েন্ট)।
  final String mark;
  final String nameBn;

  /// চিহ্নটি দেখতে কেমন।
  final String shapeBn;

  /// চিহ্নটি কী কাজ করে।
  final String soundBn;

  /// "ب" হরফের ওপর চিহ্নটি বসানো নমুনা।
  String get sample => '\u0628$mark';
}

/// বর্ণনা যাচাই বাকি।
const List<Harakah> kHarakat = <Harakah>[
  Harakah(
    id: 'fatha',
    mark: '\u064E',
    nameBn: 'জবর (ফাতহা)',
    shapeBn: 'হরফের ওপরে ছোট একটি তির্যক দাগ।',
    soundBn: 'হরফের সাথে “আ” ধ্বনি যোগ করে।',
  ),
  Harakah(
    id: 'kasra',
    mark: '\u0650',
    nameBn: 'জের (কাসরা)',
    shapeBn: 'হরফের নিচে ছোট একটি তির্যক দাগ।',
    soundBn: 'হরফের সাথে “ই” ধ্বনি যোগ করে।',
  ),
  Harakah(
    id: 'damma',
    mark: '\u064F',
    nameBn: 'পেশ (দাম্মা)',
    shapeBn: 'হরফের ওপরে ছোট “و”-এর মতো চিহ্ন।',
    soundBn: 'হরফের সাথে “উ” ধ্বনি যোগ করে।',
  ),
  Harakah(
    id: 'sukun',
    mark: '\u0652',
    nameBn: 'জযম (সুকুন)',
    shapeBn: 'হরফের ওপরে ছোট একটি বৃত্ত।',
    soundBn: 'হরফে কোনো স্বর থাকে না; আগের হরফের সাথে মিলিয়ে থেমে পড়া হয়।',
  ),
  Harakah(
    id: 'shadda',
    mark: '\u0651',
    nameBn: 'তাশদীদ (শাদ্দা)',
    shapeBn: 'হরফের ওপরে ছোট “w”-এর মতো চিহ্ন।',
    soundBn: 'হরফটি দুইবার পড়া হয়, জোর দিয়ে।',
  ),
  Harakah(
    id: 'fathatan',
    mark: '\u064B',
    nameBn: 'দুই জবর (তানউইন)',
    shapeBn: 'হরফের ওপরে পাশাপাশি দুটি জবরের দাগ।',
    soundBn: 'শব্দের শেষে “আন” ধ্বনি যোগ করে।',
  ),
  Harakah(
    id: 'kasratan',
    mark: '\u064D',
    nameBn: 'দুই জের (তানউইন)',
    shapeBn: 'হরফের নিচে পাশাপাশি দুটি জেরের দাগ।',
    soundBn: 'শব্দের শেষে “ইন” ধ্বনি যোগ করে।',
  ),
  Harakah(
    id: 'dammatan',
    mark: '\u064C',
    nameBn: 'দুই পেশ (তানউইন)',
    shapeBn: 'হরফের ওপরে দুটি পেশের চিহ্ন।',
    soundBn: 'শব্দের শেষে “উন” ধ্বনি যোগ করে।',
  ),
  Harakah(
    id: 'dagger_alef',
    mark: '\u0670',
    nameBn: 'খাড়া জবর',
    shapeBn: 'হরফের ওপরে ছোট একটি খাড়া দাগ।',
    soundBn: 'জবরের ধ্বনি লম্বা করে, টেনে পড়া হয়।',
  ),
];