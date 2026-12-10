import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/backup/domain/backup_data.dart';
import 'package:alokpath/features/backup/domain/backup_service.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/tasbih/domain/tasbih_state.dart';

import 'test_helpers.dart';

Future<AppServices> filled() async {
  final AppServices s = makeServices();
  await s.tasbih.save(const TasbihState(count: 12, target: 99));
  await s.prayerLog.toggle('2026-10-30', Salah.fajr);
  await s.prayerLog.toggle('2026-10-30', Salah.isha);
  await s.prayerLog.toggle('2026-10-29', Salah.asr);
  await s.fastLog.toggle('2026-10-29');
  await s.fastLog.toggle('2026-10-28');
  return s;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('তাসবিহ, নামাজ ও রোজা লেখায় তৈরি হয়ে আবার একই ফেরে', () async {
    final AppServices a = await filled();
    final BackupData back =
        BackupData.decode((await BackupService(a).collect()).encode());

    expect(back.tasbihCount, 12);
    expect(back.tasbihTarget, 99);
    expect(back.prayerLog, <String, List<int>>{
      '2026-10-30': <int>[0, 4],
      '2026-10-29': <int>[2],
    });
    expect(back.fastDays, <String>['2026-10-28', '2026-10-29']);
  });

  test('পুরনো ব্যাকআপ (নতুন ঘর ছাড়া) ঠিকমতো পড়া যায়', () {
    final BackupData d =
        BackupData.decode('{"app":"alokpath","version":1,"bookmarks":["1:1"]}');
    expect(d.bookmarks, <String>['1:1']);
    expect(d.tasbihCount, isNull);
    expect(d.tasbihTarget, isNull);
    expect(d.prayerLog, isEmpty);
    expect(d.fastDays, isEmpty);
  });

  test('নতুন ঘরের ভুল মান চুপচাপ বাদ পড়ে', () {
    final BackupData d = BackupData.decode(
      '{"app":"alokpath","version":1,'
      '"tasbihCount":-3,"tasbihTarget":7,'
      '"prayerLog":{"2026-13-40":[0],"2026-10-30":[9,"x",1,1],"abc":[0],"2026-10-29":5},'
      '"fastDays":["2026-10-31","2026-02-31","oops",7]}',
    );
    expect(d.tasbihCount, isNull);
    expect(d.tasbihTarget, isNull);
    expect(d.prayerLog, <String, List<int>>{
      '2026-10-30': <int>[1],
    });
    expect(d.fastDays, <String>['2026-10-31']);
  });

  test('নতুন ফোনে ফেরালে সব বসে; দ্বিতীয়বার করলে নতুন কিছু যোগ হয় না', () async {
    final AppServices a = await filled();
    final BackupData data = await BackupService(a).collect();

    final AppServices b = makeServices();
    final BackupRestoreResult r = await BackupService(b).restore(data);

    expect(r.prayerDaysAdded, 2);
    expect(r.fastDaysAdded, 2);
    expect((await b.tasbih.load()).count, 12);
    expect((await b.tasbih.load()).target, 99);
    expect(await b.prayerLog.load('2026-10-30'), <Salah>{Salah.fajr, Salah.isha});
    expect(await b.prayerLog.load('2026-10-29'), <Salah>{Salah.asr});
    expect(await b.fastLog.load(), <String>{'2026-10-28', '2026-10-29'});

    final BackupRestoreResult again = await BackupService(b).restore(data);
    expect(again.prayerDaysAdded, 0);
    expect(again.fastDaysAdded, 0);
  });

  test('ফেরানো আগের তথ্য মোছে না; চলতি তাসবিহের সংখ্যা বদলায় না', () async {
    final AppServices a = await filled();
    final BackupData data = await BackupService(a).collect();

    final AppServices b = makeServices();
    await b.tasbih.save(const TasbihState(count: 5, target: 33));
    await b.prayerLog.toggle('2026-10-30', Salah.maghrib);
    await b.fastLog.toggle('2026-09-01');
    await BackupService(b).restore(data);

    expect((await b.tasbih.load()).count, 5);
    expect((await b.tasbih.load()).target, 33);
    expect(
      await b.prayerLog.load('2026-10-30'),
      <Salah>{Salah.fajr, Salah.maghrib, Salah.isha},
    );
    expect(
      await b.fastLog.load(),
      <String>{'2026-09-01', '2026-10-28', '2026-10-29'},
    );
  });

  test('PrayerLogStore.all(): খালি দিন বাদ যায়', () async {
    final AppServices s = makeServices();
    await s.prayerLog.toggle('2026-10-30', Salah.fajr);
    await s.prayerLog.toggle('2026-10-30', Salah.fajr);
    await s.prayerLog.toggle('2026-10-31', Salah.isha);
    final Map<String, Set<Salah>> all = await s.prayerLog.all();
    expect(all.keys, <String>['2026-10-31']);
  });
}