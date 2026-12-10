// কুরআনের আয়াতের সূত্র-তালিকা: বিষয়ভিত্তিক আয়াত ও নবীদের নামের জন্য।

/// একটি বিষয় বা নবী, আর তার সাথে যুক্ত কুরআনের আয়াতের চাবি ("সূরা:আয়াত")।
/// এখানে আরবি বা অনুবাদ রাখা হয় না; পাঠ আসে কুরআন-উৎস থেকে।
class RefTopic {
  const RefTopic({
    required this.id,
    required this.titleBn,
    required this.verseKeys,
  });

  final String id;
  final String titleBn;
  final List<String> verseKeys;
}