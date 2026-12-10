import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/daily_ayah/domain/daily_ayah.dart';
import 'package:alokpath/features/daily_ayah/presentation/daily_ayah_card.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/daily_ayah_strings.dart';

import 'test_helpers.dart';

/// টেস্টের জন্য নকল কুরআন-উৎস: তালিকার প্রতিটি সূরায় ৩০০টি আয়াত।
class _FakeQuran implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async {
    final Set<int> numbers = <int>{
      for (final String k in kDailyAyahKeys) int.parse(k.split(':').first),
    };
    return <Chapter>[
      for (final int n in numbers)
        Chapter(number: n, nameBn: 'সূরা-$n', versesCount: 300),
    ];
  }

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    return List<Verse>.generate(
      300,
      (int i) => Verse(
        key: '$chapterNumber:${i + 1}',
        arabic: 'আরবি-$chapterNumber:${i + 1}',
        translation: 'অনুবাদ-$chapterNumber:${i + 1}',
      ),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  final DateTime fixedNow = DateTime(2026, 11, 2);

  Future<void> pumpCard(WidgetTester tester, QuranSource source) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: Scaffold(
          body: ListView(
            children: <Widget>[DailyAyahCard(now: () => fixedNow)],
          ),
        ),
      ),
    );
    await settle(tester);
  }

  test('তালিকার প্রতিটি আয়াতের চাবি ঠিক আকারের ও একটিও দ্বিতীয়বার নেই', () {
    for (final String k in kDailyAyahKeys) {
      expect(isValidVerseKey(k), isTrue, reason: k);
    }
    expect(kDailyAyahKeys.toSet().length, kDailyAyahKeys.length);
  });

  test('একই দিনে একই আয়াত; তালিকা ঘুরে আসে; পুরোনো তারিখে প্রথমটি', () {
    expect(dailyAyahKey(DateTime(2026, 11, 2)), dailyAyahKey(DateTime(2026, 11, 2, 23)));
    expect(dailyAyahKey(DateTime(2024, 1, 1)), kDailyAyahKeys.first);
    expect(dailyAyahKey(DateTime(2023, 5, 5)), kDailyAyahKeys.first);
    final DateTime d = DateTime(2025, 3, 10);
    expect(
      dailyAyahKey(d),
      dailyAyahKey(d.add(Duration(days: kDailyAyahKeys.length))),
    );
    expect(dailyAyahKey(DateTime(2024, 1, 2)), kDailyAyahKeys[1]);
  });

  testWidgets('কার্ডে আজকের আয়াতের আরবি, অনুবাদ ও সূত্র দেখায়',
      (WidgetTester tester) async {
    await pumpCard(tester, _FakeQuran());

    final String key = dailyAyahKey(fixedNow);
    final String n = key.split(':').first;
    final String v = key.split(':').last;

    expect(find.byKey(const Key('daily-ayah')), findsOneWidget);
    expect(find.text('আরবি-$key'), findsOneWidget);
    expect(find.text('অনুবাদ-$key'), findsOneWidget);
    expect(
      find.text('${AppStrings.surah} সূরা-$n, ${AppStrings.ayah} ${toBnDigits(v)}'),
      findsOneWidget,
    );
  });

  testWidgets('আয়াত পাওয়া না গেলে কার্ড দেখায় না', (WidgetTester tester) async {
    await pumpCard(tester, const SampleQuranSource());
    expect(find.byKey(const Key('daily-ayah')), findsNothing);
  });

  testWidgets('"কপি" চাপলে আরবি, অনুবাদ ও সূত্র একসাথে কপি হয়',
      (WidgetTester tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pumpCard(tester, _FakeQuran());
    final String key = dailyAyahKey(fixedNow);

    await tester.tap(find.byKey(const Key('daily-ayah-copy')));
    await settle(tester);

    expect(copied, isNotNull);
    expect(copied!.contains('আরবি-$key'), isTrue);
    expect(copied!.contains('অনুবাদ-$key'), isTrue);
    expect(copied!.contains(toBnDigits(key)), isTrue);
    expect(find.text(DailyAyahStrings.copied), findsOneWidget);
  });

  testWidgets('"সূরায় পড়ুন" চাপলে রিডার খোলে', (WidgetTester tester) async {
    await pumpCard(tester, _FakeQuran());

    await tester.tap(find.byKey(const Key('daily-ayah-open')));
    await settle(tester);

    expect(find.byType(ReaderScreen), findsOneWidget);
  });
}