import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/backup/domain/backup_data.dart';
import 'package:alokpath/features/backup/domain/backup_service.dart';
import 'package:alokpath/features/backup/presentation/backup_screen.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/l10n/backup_strings.dart';

import 'test_helpers.dart';

Future<AppServices> filledServices() async {
  final AppServices s = makeServices();
  await s.bookmarks.toggle('2:255');
  await s.bookmarks.toggle('1:1');
  await s.progress.save('2:10');
  await s.memorized.toggle(112);
  await s.memorized.toggle(1);
  await s.lessonProgress.markCompleted('letters-1');
  await s.settings.setDistrict(kDistricts.last);
  await s.settings.setTextScale(1.3);
  await s.settings.setHijriAdjust(1);
  await s.settings.setSehriMargin(5);
  await s.settings.setRamadanStart(DateTime.utc(2027, 2, 8));
  return s;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('BackupData', () {
    test('লেখা তৈরি করে আবার পড়লে একই তথ্য ফেরে', () async {
      final AppServices a = await filledServices();
      final BackupData data = await BackupService(a).collect();
      final BackupData back = BackupData.decode(data.encode());
      expect(back.bookmarks, <String>['1:1', '2:255']);
      expect(back.lastRead, '2:10');
      expect(back.memorized, <int>[1, 112]);
      expect(back.lessons, <String>['letters-1']);
      expect(back.districtId, kDistricts.last.id);
      expect(back.textScale, 1.3);
      expect(back.hijriAdjust, 1);
      expect(back.sehriMargin, 5);
      expect(back.ramadanStart, '2027-02-08');
    });

    test('লেখার আগে-পরে বাড়তি কথা থাকলেও পড়া যায়', () async {
      final String text = const BackupData(bookmarks: <String>['2:255']).encode();
      final BackupData back = BackupData.decode('আমার ব্যাকআপ:\n$text\nধন্যবাদ');
      expect(back.bookmarks, <String>['2:255']);
    });

    test('ভুল লেখা হলে FormatException', () {
      expect(() => BackupData.decode('hello'), throwsFormatException);
      expect(() => BackupData.decode('{"a":1}'), throwsFormatException);
      expect(() => BackupData.decode('{ভাঙা'), throwsFormatException);
      expect(
        () => BackupData.decode('{"app":"other","version":1}'),
        throwsFormatException,
      );
    });

    test('নতুন সংস্করণের ব্যাকআপে tooNew বার্তা', () {
      try {
        BackupData.decode('{"app":"alokpath","version":99}');
        fail('ছোঁড়া উচিত ছিল');
      } on FormatException catch (e) {
        expect(e.message, BackupStrings.tooNew);
      }
    });

    test('ভুল মানগুলো চুপচাপ বাদ পড়ে', () {
      final BackupData d = BackupData.decode(
        '{"app":"alokpath","version":1,'
        '"bookmarks":["x","2:255","2:255",5],'
        '"memorized":[0,1,115,"a",112],'
        '"lessons":["Bad Id","letters-1"],'
        '"lastRead":"zzz","textScale":9,"hijriAdjust":7,'
        '"ramadanStart":"2027-13-45","sehriMargin":99}',
      );
      expect(d.bookmarks, <String>['2:255']);
      expect(d.memorized, <int>[1, 112]);
      expect(d.lessons, <String>['letters-1']);
      expect(d.lastRead, isNull);
      expect(d.textScale, isNull);
      expect(d.hijriAdjust, isNull);
      expect(d.ramadanStart, isNull);
      expect(d.sehriMargin, isNull);
    });
  });

  group('BackupService', () {
    test('নতুন ফোনে ফেরালে সব বসে, বুকমার্কের ক্রম ঠিক থাকে', () async {
      final AppServices a = await filledServices();
      final BackupData data = await BackupService(a).collect();

      final AppServices b = makeServices();
      final BackupRestoreResult r = await BackupService(b).restore(data);

      expect(r.bookmarksAdded, 2);
      expect(r.memorizedAdded, 2);
      expect(r.lessonsAdded, 1);
      expect(await b.bookmarks.all(), <String>['1:1', '2:255']);
      expect(await b.progress.load(), '2:10');
      expect(await b.memorized.load(), <int>{1, 112});
      expect(await b.lessonProgress.loadCompleted(), <String>{'letters-1'});
      expect(b.settings.district.id, kDistricts.last.id);
      expect(b.settings.textScale, 1.3);
      expect(b.settings.hijriAdjust, 1);
      expect(b.settings.sehriMargin, 5);
      expect(b.settings.ramadanStart, DateTime.utc(2027, 2, 8));
    });

    test('ফেরানো আগের তথ্য মোছে না ও দুইবার করলে নতুন কিছু যোগ হয় না', () async {
      final AppServices a = await filledServices();
      final BackupData data = await BackupService(a).collect();

      final AppServices b = makeServices();
      await b.bookmarks.toggle('3:1');
      await b.progress.save('5:5');
      await BackupService(b).restore(data);
      final BackupRestoreResult again = await BackupService(b).restore(data);

      expect((await b.bookmarks.all()).toSet(), <String>{'3:1', '1:1', '2:255'});
      expect(await b.progress.load(), '5:5');
      expect(again.bookmarksAdded, 0);
      expect(again.memorizedAdded, 0);
      expect(again.lessonsAdded, 0);
    });
  });

  group('BackupScreen', () {
    Future<void> open(WidgetTester tester, AppServices s) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        AppScope(
          services: s,
          child: const MaterialApp(home: BackupScreen()),
        ),
      );
    }

    testWidgets('এক ফোনে লেখা তৈরি করে অন্য ফোনে পেস্ট করলে ফিরে আসে', (tester) async {
      final AppServices a = await filledServices();
      await open(tester, a);
      await tester.tap(find.byKey(const Key('backup-make')));
      await tester.pump();
      await tester.pump();
      final String text =
          tester.widget<TextField>(find.byKey(const Key('backup-text'))).controller!.text;
      expect(text.startsWith('{"app":"alokpath"'), isTrue);

      final AppServices b = makeServices();
      await open(tester, b);
      await tester.enterText(find.byKey(const Key('restore-input')), text);
      await tester.tap(find.byKey(const Key('restore-run')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('backup-msg')), findsOneWidget);
      expect(await b.bookmarks.all(), <String>['1:1', '2:255']);
    });

    testWidgets('ভুল লেখা পেস্ট করলে ত্রুটির বার্তা দেখায়', (tester) async {
      final AppServices b = makeServices();
      await open(tester, b);
      await tester.enterText(find.byKey(const Key('restore-input')), 'hello');
      await tester.tap(find.byKey(const Key('restore-run')));
      await tester.pump();
      expect(find.text(BackupStrings.notBackup), findsOneWidget);
      expect(await b.bookmarks.all(), isEmpty);
    });
  });
}