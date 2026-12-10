import 'package:sqflite/sqflite.dart';

/// সিঙ্ক-করা কনটেন্টের একটি সারি।
/// payload হলো QF থেকে আসা পুরো তথ্য, JSON লেখা হিসেবে।
class ContentRow {
  const ContentRow({
    required this.resourceGroup,
    required this.resourceId,
    required this.recordType,
    required this.recordKey,
    required this.payload,
  });

  final String resourceGroup;
  final String resourceId;
  final String recordType;
  final String recordKey;
  final String payload;

  Map<String, Object?> toMap(int updatedAt) {
    return <String, Object?>{
      'resource_group': resourceGroup,
      'resource_id': resourceId,
      'record_type': recordType,
      'record_key': recordKey,
      'payload': payload,
      'updated_at': updatedAt,
    };
  }

  static ContentRow fromMap(Map<String, Object?> map) {
    return ContentRow(
      resourceGroup: map['resource_group']! as String,
      resourceId: map['resource_id']! as String,
      recordType: map['record_type']! as String,
      recordKey: map['record_key']! as String,
      payload: map['payload']! as String,
    );
  }
}

class ContentRepository {
  ContentRepository(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  static const String _table = 'content_rows';
  static const String _rowWhere =
      'resource_group = ? AND resource_id = ? AND record_type = ? AND record_key = ?';

  /// একসাথে অনেক সারি বসায়। একই চাবির সারি থাকলে নতুনটি পুরনোটির জায়গা নেয়।
  /// সব সারি একটি লেনদেনে বসে: মাঝপথে ব্যর্থ হলে কিছুই বসে না।
  Future<void> upsertRows(List<ContentRow> rows) async {
    if (rows.isEmpty) return;
    final int now = _clock().millisecondsSinceEpoch;
    await _db.transaction((Transaction txn) async {
      final Batch batch = txn.batch();
      for (final ContentRow row in rows) {
        batch.insert(
          _table,
          row.toMap(now),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<ContentRow?> getRow({
    required String resourceGroup,
    required String resourceId,
    required String recordType,
    required String recordKey,
  }) async {
    final List<Map<String, Object?>> result = await _db.query(
      _table,
      where: _rowWhere,
      whereArgs: <Object?>[resourceGroup, resourceId, recordType, recordKey],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return ContentRow.fromMap(result.first);
  }

  /// একটি রিসোর্সের একটি ধরনের সব সারি। ক্রম: record_key-এর লেখার ক্রম।
  Future<List<ContentRow>> listRows({
    required String resourceGroup,
    required String resourceId,
    required String recordType,
  }) async {
    final List<Map<String, Object?>> result = await _db.query(
      _table,
      where: 'resource_group = ? AND resource_id = ? AND record_type = ?',
      whereArgs: <Object?>[resourceGroup, resourceId, recordType],
      orderBy: 'record_key ASC',
    );
    return result.map(ContentRow.fromMap).toList();
  }

  Future<int> deleteRow({
    required String resourceGroup,
    required String resourceId,
    required String recordType,
    required String recordKey,
  }) {
    return _db.delete(
      _table,
      where: _rowWhere,
      whereArgs: <Object?>[resourceGroup, resourceId, recordType, recordKey],
    );
  }

  /// একটি রিসোর্সের (যেমন একটি অনুবাদের) সব সারি মুছে ফেলে।
  Future<int> deleteResource({
    required String resourceGroup,
    required String resourceId,
  }) {
    return _db.delete(
      _table,
      where: 'resource_group = ? AND resource_id = ?',
      whereArgs: <Object?>[resourceGroup, resourceId],
    );
  }

  Future<int> count({
    required String resourceGroup,
    required String resourceId,
  }) async {
    final List<Map<String, Object?>> result = await _db.rawQuery(
      'SELECT COUNT(*) AS c FROM $_table WHERE resource_group = ? AND resource_id = ?',
      <Object?>[resourceGroup, resourceId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}