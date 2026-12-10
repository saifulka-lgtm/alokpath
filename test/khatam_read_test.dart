import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/khatam/domain/juz_starts.dart';
import 'package:alokpath/features/khatam/domain/khatam_plan.dart';
import 'package:alokpath/features/khatam/presentation/khatam_screen.dart';
import 'package:alokpath/features/prayer_log/domain/prayer_log.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';

import 'test_helpers.dart';

void main() {
  test('৩০টি পারার শুরুর আয়াত ঠিক আছে: সংখ্যা, বৈধ কী, ক্রম', () {
    expect(kJuzStartKeys.length, 30);
    int lastSurah = 0;
    int lastAyah = 0;
    for (final String k in kJuzStartKeys) {
      expect(isValidVerseKey(k), isTrue, reason: k);
      final List<String> p = k.split(':');
      final int s = int.parse(p[0]);
      final int a = int.parse(p[1]);
      expect(s > lastSurah || (s == lastSurah && a > lastAyah), isTrue,
          reason: '$k আগেরটির পরে আসেনি');
      lastSurah = s;
      lastAyah = a;
    }
    expect(juzStartKey(3), '2:253');
    expect(juzStartKey(0), isNull);
    expect(juzStartKey(31), isNull);
    expect(surahOfKey('18:75'), 18);
  });

  Future<AppServices> servicesWith(int juzDone, DateTime now) async {
    final MemoryKhatamStore store = MemoryKhatamStore();
    await store.save(
      KhatamPlan(startKey: dateKey(now), days: 30, juzDone: juzDone),
    );
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      khatam: store,
    );
  }

  Future<void> pumpKhatam(
    WidgetTester tester,
    AppServices services,
    DateTime now,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: KhatamScreen(now: () => now),
      ),
    );
    await settle(tester);
  }

  testWidgets('"পারা ১ পড়ুন" চাপলে পড়ার পাতা খোলে', (WidgetTester tester) async {
    final DateTime now = DateTime(2026, 11, 4);
    final AppServices services = await servicesWith(0, now);
    await pumpKhatam(tester, services, now);

    await tester.tap(find.byKey(const Key('khatam-read')));
    await settle(tester);
    await settle(tester);

    expect(find.byType(ReaderScreen), findsOneWidget);
  });

  testWidgets('নমুনা কুরআনে অন্য সূরার পারা হলে বার্তা আসে, পাতা খোলে না',
      (WidgetTester tester) async {
    final DateTime now = DateTime(2026, 11, 4);
    final AppServices services = await servicesWith(1, now);
    await pumpKhatam(tester, services, now);

    await tester.tap(find.byKey(const Key('khatam-read')));
    await settle(tester);

    expect(find.byType(ReaderScreen), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('খতম শেষ হলে "পড়ুন" বোতাম থাকে না', (WidgetTester tester) async {
    final DateTime now = DateTime(2026, 11, 4);
    final AppServices services = await servicesWith(30, now);
    await pumpKhatam(tester, services, now);

    expect(find.byKey(const Key('khatam-read')), findsNothing);
  });
}