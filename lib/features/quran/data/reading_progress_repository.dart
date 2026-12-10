import 'package:sqflite/sqflite.dart';

import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/quran/domain/quran_stores.dart';

/// "শেষ পড়া" মনে রাখে। সবসময় সর্বোচ্চ একটি সারি থাকে।
class ReadingProgressRepository implements ReadingProgressStore {
  ReadingProgressRepository(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  static const String _table = 'reading_progress';

  @override
  Future<void> save(String verseKey) async {
    checkVerseKey(verseKey);
    await _db.insert(
      _table,
      <String, Object?>{
        'id': 1,
        'verse_key': verseKey,
        'updated_at': _clock().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// শেষ পড়া আয়াতের কী। কখনো না পড়লে null।
  @override
  Future<String?> load() async {
    final List<Map<String, Object?>> result = await _db.query(_table, limit: 1);
    if (result.isEmpty) return null;
    return result.first['verse_key']! as String;
  }
}