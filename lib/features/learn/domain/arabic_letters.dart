/// আরবি বর্ণমালার একটি হরফ।
class ArabicLetter {
  const ArabicLetter({
    required this.id,
    required this.char,
    required this.nameBn,
    this.joinsNext = true,
  });

  final String id;
  final String char;

  /// বাংলা নাম। বানান যাচাই বাকি।
  final String nameBn;

  /// পরের হরফের সাথে জোড়া লাগে কি না (ا د ذ ر ز و লাগে না)।
  final bool joinsNext;

  String get isolated => char;

  // ZWJ (U+200D) দিয়ে ফন্টকে জোড়ার রূপ বানাতে বলা হয়।
  String get initial => joinsNext ? '$char\u200D' : char;
  String get medial => joinsNext ? '\u200D$char\u200D' : '\u200D$char';
  String get finalForm => '\u200D$char';
}

/// ২৯টি হরফ (নূরানী পদ্ধতির মতো হামযা সহ; ইমাম সাহেবের মতামতে)।
const List<ArabicLetter> kArabicLetters = <ArabicLetter>[
  ArabicLetter(id: 'alif', char: '\u0627', nameBn: 'আলিফ', joinsNext: false),
  ArabicLetter(id: 'ba', char: '\u0628', nameBn: 'বা'),
  ArabicLetter(id: 'ta', char: '\u062A', nameBn: 'তা'),
  ArabicLetter(id: 'tha', char: '\u062B', nameBn: 'ছা'),
  ArabicLetter(id: 'jim', char: '\u062C', nameBn: 'জীম'),
  ArabicLetter(id: 'ha_big', char: '\u062D', nameBn: 'হা (বড় হা)'),
  ArabicLetter(id: 'kha', char: '\u062E', nameBn: 'খা'),
  ArabicLetter(id: 'dal', char: '\u062F', nameBn: 'দাল', joinsNext: false),
  ArabicLetter(id: 'dhal', char: '\u0630', nameBn: 'যাল', joinsNext: false),
  ArabicLetter(id: 'ra', char: '\u0631', nameBn: 'রা', joinsNext: false),
  ArabicLetter(id: 'zay', char: '\u0632', nameBn: 'যা', joinsNext: false),
  ArabicLetter(id: 'sin', char: '\u0633', nameBn: 'সীন'),
  ArabicLetter(id: 'shin', char: '\u0634', nameBn: 'শীন'),
  ArabicLetter(id: 'sad', char: '\u0635', nameBn: 'সোয়াদ'),
  ArabicLetter(id: 'dad', char: '\u0636', nameBn: 'দোয়াদ'),
  ArabicLetter(id: 'tah', char: '\u0637', nameBn: 'তোয়া'),
  ArabicLetter(id: 'zah', char: '\u0638', nameBn: 'যোয়া'),
  ArabicLetter(id: 'ain', char: '\u0639', nameBn: 'আইন'),
  ArabicLetter(id: 'ghain', char: '\u063A', nameBn: 'গাইন'),
  ArabicLetter(id: 'fa', char: '\u0641', nameBn: 'ফা'),
  ArabicLetter(id: 'qaf', char: '\u0642', nameBn: 'ক্বাফ'),
  ArabicLetter(id: 'kaf', char: '\u0643', nameBn: 'কাফ'),
  ArabicLetter(id: 'lam', char: '\u0644', nameBn: 'লাম'),
  ArabicLetter(id: 'mim', char: '\u0645', nameBn: 'মীম'),
  ArabicLetter(id: 'nun', char: '\u0646', nameBn: 'নূন'),
  ArabicLetter(id: 'ha_small', char: '\u0647', nameBn: 'হা (ছোট হা)'),
  ArabicLetter(id: 'waw', char: '\u0648', nameBn: 'ওয়াও', joinsNext: false),
  ArabicLetter(id: 'hamza', char: '\u0621', nameBn: 'হামযা', joinsNext: false),
  ArabicLetter(id: 'ya', char: '\u064A', nameBn: 'ইয়া'),
];