import 'package:sqflite/sqflite.dart';

/// ফোনের লোকাল ডাটাবেস (SQLite) খোলে ও টেবিল বানায়।
class AppDatabase {
  AppDatabase._();

  static const int schemaVersion = 1;
  static const String fileName = 'alokpath.db';

  /// factory ও path শুধু টেস্টের জন্য। অ্যাপে কিছু না দিলেই চলে।
  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final DatabaseFactory dbFactory = factory ?? databaseFactory;
    final String dbPath =
        path ?? '${await dbFactory.getDatabasesPath()}/$fileName';

    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        singleInstance: dbPath != inMemoryDatabasePath,
        onCreate: _onCreate,
      ),
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // QF থেকে সিঙ্ক-করা সব সারি (আরবি, অনুবাদ, তাফসির ইত্যাদি)।
    await db.execute('''
      CREATE TABLE content_rows (
        resource_group TEXT NOT NULL,
        resource_id TEXT NOT NULL,
        record_type TEXT NOT NULL,
        record_key TEXT NOT NULL,
        payload TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        PRIMARY KEY (resource_group, resource_id, record_type, record_key)
      )
    ''');

    // সিঙ্ক কতদূর হলো তার হিসাব।
    await db.execute('''
      CREATE TABLE sync_state (
        scope TEXT PRIMARY KEY NOT NULL,
        sync_token TEXT,
        last_synced_at INTEGER,
        status TEXT NOT NULL
      )
    ''');

    // ব্যবহারকারীর বুকমার্ক।
    await db.execute('''
      CREATE TABLE bookmarks (
        verse_key TEXT PRIMARY KEY NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // শেষ কোথায় পড়া হয়েছিল (সবসময় সর্বোচ্চ একটি সারি)।
    await db.execute('''
      CREATE TABLE reading_progress (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        verse_key TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }
}