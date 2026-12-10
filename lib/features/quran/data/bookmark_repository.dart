import 'package:sqflite/sqflite.dart';

import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/quran/domain/quran_stores.dart';

class BookmarkRepository implements BookmarkStore {
  BookmarkRepository(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  static const String _table = 'bookmarks';

  /// বুকমার্ক থাকলে সরায়, না থাকলে যোগ করে।
  /// ফল: এখন বুকমার্ক আছে কি না।
  @override
  Future<bool> toggle(String verseKey) async {
    checkVerseKey(verseKey);
    if (await isBookmarked(verseKey)) {
      await _db.delete(
        _table,
        where: 'verse_key = ?',
        whereArgs: <Object?>[verseKey],
      );
      return false;
    }
    await _db.insert(_table, <String, Object?>{
      'verse_key': verseKey,
      'created_at': _clock().millisecondsSinceEpoch,
    });
    return true;
  }

  @override
  Future<bool> isBookmarked(String verseKey) async {
    checkVerseKey(verseKey);
    final List<Map<String, Object?>> result = await _db.query(
      _table,
      where: 'verse_key = ?',
      whereArgs: <Object?>[verseKey],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  /// সব বুকমার্ক, নতুনগুলো আগে।
  @override
  Future<List<String>> all() async {
    final List<Map<String, Object?>> result = await _db.query(
      _table,
      orderBy: 'created_at DESC, verse_key ASC',
    );
    return result.map((Map<String, Object?> r) => r['verse_key']! as String).toList();
  }
}