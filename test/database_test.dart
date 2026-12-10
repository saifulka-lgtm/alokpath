import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:alokpath/core/database/app_database.dart';
import 'package:alokpath/core/database/content_repository.dart';
import 'package:alokpath/core/database/sync_state_repository.dart';
import 'package:alokpath/features/quran/data/bookmark_repository.dart';
import 'package:alokpath/features/quran/data/reading_progress_repository.dart';

/// প্রতিবার ১ সেকেন্ড করে এগোয়, যাতে ক্রম পরীক্ষা করা যায়।
DateTime Function() steppingClock() {
  int seconds = 0;
  return () => DateTime.fromMillisecondsSinceEpoch(1700000000000 + (seconds++) * 1000);
}

ContentRow row(String key, String payload) {
  return ContentRow(
    resourceGroup: 'translations',
    resourceId: '19',
    recordType: 'verse',
    recordKey: key,
    payload: payload,
  );
}

void main() {
  sqfliteFfiInit();

  late Database db;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('চারটি টেবিল তৈরি হয়', () async {
    final List<Map<String, Object?>> result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    );
    final List<Object?> names = result.map((Map<String, Object?> r) => r['name']).toList();

    expect(names, containsAll(<String>['bookmarks', 'content_rows', 'reading_progress', 'sync_state']));
  });

  group('ContentRepository', () {
    test('সারি বসিয়ে আবার পড়া যায়', () async {
      final ContentRepository repo = ContentRepository(db);
      await repo.upsertRows(<ContentRow>[row('1:1', '{"a":1}'), row('1:2', '{"a":2}')]);

      final ContentRow? found = await repo.getRow(
        resourceGroup: 'translations',
        resourceId: '19',
        recordType: 'verse',
        recordKey: '1:2',
      );
      expect(found, isNotNull);
      expect(found!.payload, '{"a":2}');
    });

    test('একই চাবির সারি নতুনটি দিয়ে বদলে যায়, বাড়তি সারি হয় না', () async {
      final ContentRepository repo = ContentRepository(db);
      await repo.upsertRows(<ContentRow>[row('1:1', 'পুরনো')]);
      await repo.upsertRows(<ContentRow>[row('1:1', 'নতুন')]);

      expect(await repo.count(resourceGroup: 'translations', resourceId: '19'), 1);
      final ContentRow? found = await repo.getRow(
        resourceGroup: 'translations',
        resourceId: '19',
        recordType: 'verse',
        recordKey: '1:1',
      );
      expect(found!.payload, 'নতুন');
    });

    test('listRows ও deleteRow ঠিকমতো কাজ করে', () async {
      final ContentRepository repo = ContentRepository(db);
      await repo.upsertRows(<ContentRow>[row('1:2', 'খ'), row('1:1', 'ক')]);

      final List<ContentRow> rows = await repo.listRows(
        resourceGroup: 'translations',
        resourceId: '19',
        recordType: 'verse',
      );
      expect(rows.map((ContentRow r) => r.recordKey).toList(), <String>['1:1', '1:2']);

      final int deleted = await repo.deleteRow(
        resourceGroup: 'translations',
        resourceId: '19',
        recordType: 'verse',
        recordKey: '1:1',
      );
      expect(deleted, 1);
      expect(await repo.count(resourceGroup: 'translations', resourceId: '19'), 1);
    });

    test('deleteResource শুধু ওই রিসোর্সের সারি মোছে', () async {
      final ContentRepository repo = ContentRepository(db);
      await repo.upsertRows(<ContentRow>[
        row('1:1', 'ক'),
        const ContentRow(
          resourceGroup: 'translations',
          resourceId: '20',
          recordType: 'verse',
          recordKey: '1:1',
          payload: 'অন্য',
        ),
      ]);

      await repo.deleteResource(resourceGroup: 'translations', resourceId: '19');

      expect(await repo.count(resourceGroup: 'translations', resourceId: '19'), 0);
      expect(await repo.count(resourceGroup: 'translations', resourceId: '20'), 1);
    });

    test('খালি তালিকা দিলে কিছু ঘটে না', () async {
      final ContentRepository repo = ContentRepository(db);
      await repo.upsertRows(<ContentRow>[]);
      expect(await repo.count(resourceGroup: 'translations', resourceId: '19'), 0);
    });
  });

  group('BookmarkRepository', () {
    test('toggle যোগ করে, আবার করলে সরায়', () async {
      final BookmarkRepository repo = BookmarkRepository(db);

      expect(await repo.toggle('2:255'), isTrue);
      expect(await repo.isBookmarked('2:255'), isTrue);
      expect(await repo.toggle('2:255'), isFalse);
      expect(await repo.isBookmarked('2:255'), isFalse);
    });

    test('নতুন বুকমার্ক তালিকায় আগে আসে', () async {
      final BookmarkRepository repo = BookmarkRepository(db, clock: steppingClock());
      await repo.toggle('1:1');
      await repo.toggle('2:255');
      await repo.toggle('36:1');

      expect(await repo.all(), <String>['36:1', '2:255', '1:1']);
    });

    test('ভুল চাবিতে ArgumentError', () async {
      final BookmarkRepository repo = BookmarkRepository(db);

      expect(() => repo.toggle('abc'), throwsArgumentError);
      expect(() => repo.toggle('2-255'), throwsArgumentError);
      expect(() => repo.toggle(''), throwsArgumentError);
    });
  });

  group('ReadingProgressRepository', () {
    test('শুরুতে null, সেভের পর সেই মান', () async {
      final ReadingProgressRepository repo = ReadingProgressRepository(db);

      expect(await repo.load(), isNull);
      await repo.save('18:10');
      expect(await repo.load(), '18:10');
    });

    test('আবার সেভ করলে আগেরটি বদলে যায়, সারি একটিই থাকে', () async {
      final ReadingProgressRepository repo = ReadingProgressRepository(db);
      await repo.save('1:1');
      await repo.save('2:5');

      expect(await repo.load(), '2:5');
      final List<Map<String, Object?>> rows = await db.query('reading_progress');
      expect(rows.length, 1);
    });

    test('ভুল চাবিতে ArgumentError', () async {
      final ReadingProgressRepository repo = ReadingProgressRepository(db);
      expect(() => repo.save('x'), throwsArgumentError);
    });
  });

  group('SyncStateRepository', () {
    test('শুরুতে null, সেভের পর একই তথ্য ফেরত আসে', () async {
      final SyncStateRepository repo = SyncStateRepository(db);
      expect(await repo.load('s1'), isNull);

      final DateTime when = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      await repo.save(SyncState(
        scope: 's1',
        status: SyncState.statusComplete,
        syncToken: 'tok-1',
        lastSyncedAt: when,
      ));

      final SyncState? loaded = await repo.load('s1');
      expect(loaded, isNotNull);
      expect(loaded!.syncToken, 'tok-1');
      expect(loaded.status, SyncState.statusComplete);
      expect(loaded.lastSyncedAt, when);
    });

    test('একই scope আবার সেভ করলে বদলে যায়', () async {
      final SyncStateRepository repo = SyncStateRepository(db);
      await repo.save(const SyncState(scope: 's1', status: SyncState.statusPartial));
      await repo.save(const SyncState(
        scope: 's1',
        status: SyncState.statusComplete,
        syncToken: 'নতুন',
      ));

      final SyncState? loaded = await repo.load('s1');
      expect(loaded!.syncToken, 'নতুন');
      expect(loaded.status, SyncState.statusComplete);
    });

    test('clear মুছে দেয়', () async {
      final SyncStateRepository repo = SyncStateRepository(db);
      await repo.save(const SyncState(scope: 's1', status: SyncState.statusPartial));
      await repo.clear('s1');
      expect(await repo.load('s1'), isNull);
    });

    test('isStale: সম্পূর্ণ নয় বা ৭ দিন পার হলে true', () {
      final DateTime now = DateTime.utc(2026, 10, 26);

      expect(
        const SyncState(scope: 's', status: SyncState.statusPartial).isStale(now),
        isTrue,
      );
      expect(
        SyncState(
          scope: 's',
          status: SyncState.statusComplete,
          lastSyncedAt: now.subtract(const Duration(days: 3)),
        ).isStale(now),
        isFalse,
      );
      expect(
        SyncState(
          scope: 's',
          status: SyncState.statusComplete,
          lastSyncedAt: now.subtract(const Duration(days: 7)),
        ).isStale(now),
        isTrue,
      );
    });
  });
}