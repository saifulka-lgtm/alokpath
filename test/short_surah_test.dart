import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/learn/data/shared_prefs_memorized_store.dart';
import 'package:alokpath/features/learn/domain/short_surahs.dart';
import 'package:alokpath/features/learn/presentation/short_surahs_screen.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/short_surah_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('ছোট সূরার তালিকা: ১১টি, নম্বর অনন্য, ফাতিহা প্রথমে', () {
    expect(kShortSurahNumbers.length, 11);
    expect(kShortSurahNumbers.toSet().length, 11);
    expect(kShortSurahNumbers.first, 1);
    expect(kShortSurahNumbers.last, 114);
  });

  test('pickShortSurahs তালিকার ক্রমে বাছে ও না-থাকা বাদ দেয়', () {
    const List<Chapter> all = <Chapter>[
      Chapter(number: 2, nameBn: 'ক', versesCount: 1),
      Chapter(number: 112, nameBn: 'খ', versesCount: 1),
      Chapter(number: 1, nameBn: 'গ', versesCount: 1),
    ];
    expect(
      pickShortSurahs(all).map((Chapter c) => c.number).toList(),
      <int>[1, 112],
    );
  });

  test('মেমরি-সংরক্ষণ: চিহ্ন দিলে থাকে, আবার দিলে উঠে যায়', () async {
    final MemoryMemorizedStore store = MemoryMemorizedStore();
    expect(await store.load(), isEmpty);
    expect(await store.toggle(112), isTrue);
    expect(await store.load(), <int>{112});
    expect(await store.toggle(112), isFalse);
    expect(await store.load(), isEmpty);
  });

  test('ফোনে-সংরক্ষণ নতুন বস্তুতেও চিহ্ন ফেরত দেয়', () async {
    await SharedPrefsMemorizedStore().toggle(1);
    await SharedPrefsMemorizedStore().toggle(112);
    await SharedPrefsMemorizedStore().toggle(1);
    expect(await SharedPrefsMemorizedStore().load(), <int>{112});
  });

  testWidgets('ছোট সূরার পেজ: তালিকা, মুখস্থ-চিহ্ন ও রিডার খোলা',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppServices services = makeServices();
    await tester.pumpWidget(
      AppScope(
        services: services,
        child: const MaterialApp(home: ShortSurahsScreen()),
      ),
    );
    await settle(tester);

    // নমুনা-উৎসে শুধু ফাতিহা ও ইখলাস আছে।
    expect(find.text('আল-ফাতিহা'), findsOneWidget);
    expect(find.text('আল-ইখলাস'), findsOneWidget);
    expect(find.text(ShortSurahStrings.progress('০', '২')), findsOneWidget);

    await tester.tap(find.byTooltip(ShortSurahStrings.markTooltip).first);
    await settle(tester);

    expect(find.text(ShortSurahStrings.progress('১', '২')), findsOneWidget);
    expect(find.byTooltip(ShortSurahStrings.unmarkTooltip), findsOneWidget);
    expect(await services.memorized.load(), <int>{1});

    await tester.tap(find.text('আল-ইখলাস'));
    await settle(tester);
    expect(find.byType(ReaderScreen), findsOneWidget);
  });
}