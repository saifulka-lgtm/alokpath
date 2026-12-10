/// একটি সূরা।
class Chapter {
  const Chapter({
    required this.number,
    required this.nameBn,
    required this.versesCount,
    this.bismillah,
  });

  final int number;
  final String nameBn;
  final int versesCount;

  /// সূরার শুরুর বিসমিল্লাহ (আরবি ও অনুবাদ), শিরোনাম হিসেবে দেখানোর জন্য।
  /// ফাতিহা, তাওবা, বা আলাদা করা না গেলে null।
  final Verse? bismillah;
}

/// একটি আয়াত। key হলো "সূরা:আয়াত", যেমন "2:255"।
class Verse {
  const Verse({
    required this.key,
    required this.arabic,
    required this.translation,
  });

  final String key;
  final String arabic;
  final String translation;

  /// আয়াত নম্বর (key-র শেষ অংশ)।
  int get number => int.parse(key.split(':').last);
}