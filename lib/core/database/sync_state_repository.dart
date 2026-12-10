import 'package:sqflite/sqflite.dart';

/// একটি সিঙ্ক-পরিধির (scope) অবস্থা। scope হলো যেমন
/// "quran_core:1;translations:19" এর মতো রিসোর্সের তালিকা।
class SyncState {
  const SyncState({
    required this.scope,
    required this.status,
    this.syncToken,
    this.lastSyncedAt,
  });

  static const String statusPartial = 'partial';
  static const String statusComplete = 'complete';

  /// সর্বোচ্চ কত দিন সিঙ্ক না করে থাকা চলবে (QF-এর নিয়ম: অন্তত ৭ দিনে একবার)।
  static const Duration maxAge = Duration(days: 7);

  final String scope;
  final String status;

  /// পরবর্তী সিঙ্কের টোকেন। শুধু সম্পূর্ণ সিঙ্কের পর সংরক্ষণ করব।
  final String? syncToken;
  final DateTime? lastSyncedAt;

  /// আবার সিঙ্ক করা দরকার কি না।
  bool isStale(DateTime now) {
    if (status != statusComplete || lastSyncedAt == null) return true;
    return now.difference(lastSyncedAt!) >= maxAge;
  }
}

class SyncStateRepository {
  SyncStateRepository(this._db);

  final Database _db;

  static const String _table = 'sync_state';

  Future<SyncState?> load(String scope) async {
    final List<Map<String, Object?>> result = await _db.query(
      _table,
      where: 'scope = ?',
      whereArgs: <Object?>[scope],
      limit: 1,
    );
    if (result.isEmpty) return null;

    final Map<String, Object?> row = result.first;
    final int? lastMs = row['last_synced_at'] as int?;
    return SyncState(
      scope: row['scope']! as String,
      status: row['status']! as String,
      syncToken: row['sync_token'] as String?,
      lastSyncedAt:
          lastMs == null ? null : DateTime.fromMillisecondsSinceEpoch(lastMs),
    );
  }

  Future<void> save(SyncState state) async {
    await _db.insert(
      _table,
      <String, Object?>{
        'scope': state.scope,
        'sync_token': state.syncToken,
        'last_synced_at': state.lastSyncedAt?.millisecondsSinceEpoch,
        'status': state.status,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clear(String scope) async {
    await _db.delete(_table, where: 'scope = ?', whereArgs: <Object?>[scope]);
  }
}