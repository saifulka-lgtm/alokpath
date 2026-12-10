import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/backup/domain/backup_data.dart';
import 'package:alokpath/features/backup/domain/backup_service.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('খতম পরিকল্পনা লেখায় তৈরি হয়ে আবার একই ফেরে', () async {
    final AppServices a = makeServices();
    await a.khatam.save(
      const KhatamPlan(startKey: '2026-10-31', days: 90, juzDone: 7),
    );
    final BackupData back =
        BackupData.decode((await BackupService(a).collect()).encode());

    expect(back.khatamStart, '2026-10-31');
    expect(back.khatamDays, 90);
    expect(back.khatamDone, 7);
  });

  test('পরিকল্পনা না থাকলে লেখায় খতমের ঘর থাকে না', () async {
    final AppServices a = makeServices();
    final String text = (await BackupService(a).collect()).encode();
    expect(text.contains('khatam'), isFalse);
    final BackupData back = BackupData.decode(text);
    expect(back.khatamStart, isNull);
    expect(back.khatamDays, isNull);
    expect(back.khatamDone, isNull);
  });

  test('খতমের ভুল মান চুপচাপ বাদ পড়ে', () {
    final BackupData bad = BackupData.decode(
      '{"app":"alokpath","version":1,'
      '"khatamStart":"2026-02-31","khatamDays":30,"khatamDone":3}',
    );
    expect(bad.khatamStart, isNull);

    final BackupData badDays = BackupData.decode(
      '{"app":"alokpath","version":1,'
      '"khatamStart":"2026-10-31","khatamDays":45,"khatamDone":3}',
    );
    expect(badDays.khatamDays, isNull);

    final BackupData partial = BackupData.decode(
      '{"app":"alokpath","version":1,"khatamStart":"2026-10-31"}',
    );
    expect(partial.khatamStart, isNull);

    final BackupData clamped = BackupData.decode(
      '{"app":"alokpath","version":1,'
      '"khatamStart":"2026-10-31","khatamDays":30,"khatamDone":99}',
    );
    expect(clamped.khatamDone, 30);
  });

  test('ফেরানো: পরিকল্পনা না থাকলে ফিরে আসে', () async {
    final AppServices b = makeServices();
    final BackupRestoreResult r = await BackupService(b).restore(
      const BackupData(khatamStart: '2026-10-31', khatamDays: 60, khatamDone: 5),
    );
    expect(r.khatamRestored, isTrue);
    final KhatamPlan? plan = await b.khatam.load();
    expect(plan!.days, 60);
    expect(plan.juzDone, 5);
  });

  test('ফেরানো: আগে থেকে পরিকল্পনা থাকলে বদলায় না', () async {
    final AppServices b = makeServices();
    await b.khatam.save(
      const KhatamPlan(startKey: '2026-11-01', days: 30, juzDone: 2),
    );
    final BackupRestoreResult r = await BackupService(b).restore(
      const BackupData(khatamStart: '2026-10-31', khatamDays: 60, khatamDone: 5),
    );
    expect(r.khatamRestored, isFalse);
    final KhatamPlan? plan = await b.khatam.load();
    expect(plan!.days, 30);
    expect(plan.juzDone, 2);
  });

  test('ফেরানো: ব্যাকআপে খতম না থাকলে কিছু বদলায় না', () async {
    final AppServices b = makeServices();
    final BackupRestoreResult r =
        await BackupService(b).restore(const BackupData());
    expect(r.khatamRestored, isFalse);
    expect(await b.khatam.load(), isNull);
  });
}