import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/backup/domain/backup_data.dart';
import 'package:alokpath/features/backup/domain/backup_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('অভ্যাস লেখায় তৈরি হয়ে আবার একই ফেরে', () async {
    final AppServices a = makeServices();
    await a.habits.saveHabits(<String>['কুরআন পড়া', 'শুকরিয়া লেখা']);
    final BackupData back =
        BackupData.decode((await BackupService(a).collect()).encode());
    expect(back.habits, <String>['কুরআন পড়া', 'শুকরিয়া লেখা']);
  });

  test('অভ্যাস না থাকলে লেখায় অভ্যাসের ঘর থাকে না', () async {
    final AppServices a = makeServices();
    final String text = (await BackupService(a).collect()).encode();
    expect(text.contains('habits'), isFalse);
    expect(BackupData.decode(text).habits, isEmpty);
  });

  test('ভাবনার খাতার লেখা ব্যাকআপে যায় না', () async {
    final AppServices a = makeServices();
    await a.habits.saveHabits(<String>['ক']);
    final String text = (await BackupService(a).collect()).encode();
    expect(text.contains('journal'), isFalse);
  });

  test('অভ্যাসের ভুল মান চুপচাপ বাদ পড়ে; সর্বোচ্চ তিনটি', () {
    final BackupData d = BackupData.decode(
      '{"app":"alokpath","version":1,'
      '"habits":["ক", 5, "", "ক", "খ", "গ", "ঘ", null]}',
    );
    expect(d.habits, <String>['ক', 'খ', 'গ']);

    final BackupData notList = BackupData.decode(
      '{"app":"alokpath","version":1,"habits":"ক"}',
    );
    expect(notList.habits, isEmpty);
  });

  test('ফেরানো: অভ্যাস না থাকলে ফিরে আসে', () async {
    final AppServices b = makeServices();
    final BackupRestoreResult r = await BackupService(b).restore(
      const BackupData(habits: <String>['ক', 'খ']),
    );
    expect(r.habitsRestored, isTrue);
    expect(await b.habits.loadHabits(), <String>['ক', 'খ']);
  });

  test('ফেরানো: আগে থেকে অভ্যাস থাকলে বদলায় না', () async {
    final AppServices b = makeServices();
    await b.habits.saveHabits(<String>['আগের']);
    final BackupRestoreResult r = await BackupService(b).restore(
      const BackupData(habits: <String>['ক', 'খ']),
    );
    expect(r.habitsRestored, isFalse);
    expect(await b.habits.loadHabits(), <String>['আগের']);
  });

  test('ফেরানো: ব্যাকআপে অভ্যাস না থাকলে কিছু বদলায় না', () async {
    final AppServices b = makeServices();
    final BackupRestoreResult r =
        await BackupService(b).restore(const BackupData());
    expect(r.habitsRestored, isFalse);
    expect(await b.habits.loadHabits(), isEmpty);
  });
}