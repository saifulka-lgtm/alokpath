/// বুকমার্ক রাখার চুক্তি।
abstract class BookmarkStore {
  /// আছে থাকলে সরায়, না থাকলে যোগ করে। ফল: এখন বুকমার্ক আছে কি না।
  Future<bool> toggle(String verseKey);

  Future<bool> isBookmarked(String verseKey);

  /// সব বুকমার্ক, নতুনগুলো আগে।
  Future<List<String>> all();
}

/// "শেষ পড়া" রাখার চুক্তি।
abstract class ReadingProgressStore {
  Future<void> save(String verseKey);

  /// কখনো না পড়লে null।
  Future<String?> load();
}