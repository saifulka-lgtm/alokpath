import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/dua/domain/daily_dua.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/dua/presentation/dua_detail_screen.dart';
import 'package:alokpath/features/dua/presentation/todays_dua_card.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';

import 'test_helpers.dart';

/// ১১৪টি সূরা: প্রথম ১১৩টিতে ৫৫টি করে, শেষটিতে ২১টি আয়াত। মোট ঠিক ৬২৩৬ (পরীক্ষার ছক)।
List<Chapter> _allChapters() => <Chapter>[
      for (int n = 1; n <= 114; n++)
        Chapter(number: n, nameBn: 'সূরা $n', versesCount: n < 114 ? 55 : 21),
    ];

class _Source implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => _allChapters();

  @override
  Future<List<Verse>> verses(int chapterNumber) async => <Verse>[
        for (int i = 1; i <= 55; i++)
          Verse(
            key: '$chapterNumber:$i',
            arabic: 'আরবি-$chapterNumber:$i',
            translation: 'অনুবাদ-$chapterNumber:$i',
          ),
      ];
}

class _Player implements AyahPlayer {
  final StreamController<AyahPlayerEvent> _c =
      StreamController<AyahPlayerEvent>.broadcast();
  final List<String> played = <String>[];

  @override
  bool get available => true;

  @override
  Stream<AyahPlayerEvent> get events => _c.stream;

  @override
  Future<void> play(String url) async {
    played.add(url);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await _c.close();
  }
}

/// পরীক্ষার ছকে (৫৫ আয়াত পর্যন্ত) যে দোয়ার সব আয়াত বৈধ।
bool _small(Dua d) =>
    d.verseKeys.every((String k) => int.parse(k.split(':').last) <= 55);

/// শর্ত মেলে এমন প্রথম দিন খোঁজে।
DateTime _dayWhere(bool Function(Dua) test) {
  for (int i = 0; i < kDailyDuaPool.length; i++) {
    final DateTime d = DateTime(2024, 1, 1 + i);
    if (test(dailyDua(d))) return d;
  }
  throw StateError('কোনো দিন মেলেনি');
}

Future<void> _pump(WidgetTester tester, AppServices services, Widget child) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (BuildContext context, Widget? c) =>
          AppScope(services: services, child: c!),
      home: Scaffold(body: ListView(children: <Widget>[child])),
    ),
  );
  await settle(tester);
}

AppServices _audioServices(_Player p) {
  final _Source source = _Source();
  return AppServices(
    quranSource: source,
    bookmarks: InMemoryBookmarks(),
    progress: InMemoryProgress(),
    audio: AyahAudioController(player: p, chapters: source.chapters),
  );
}

void main() {
  test('আজকের দোয়া: একই দিনে একই, পরের দিনে আলাদা, তালিকা শেষে ঘুরে আসে', () {
    final DateTime d = DateTime(2024, 3, 5);
    expect(dailyDua(d).id, dailyDua(DateTime(2024, 3, 5, 23, 59)).id);
    expect(dailyDua(d).id == dailyDua(DateTime(2024, 3, 6)).id, isFalse);

    final int n = kDailyDuaPool.length;
    expect(dailyDua(d).id, dailyDua(DateTime(2024, 3, 5 + n)).id);
    expect(kDailyDuaPool.map((Dua x) => x.id).toSet().length, n);
    expect(dailyDua(DateTime(2023, 1, 1)).id, kDailyDuaPool.first.id);
  });

  testWidgets('আজকের দোয়া কার্ডের "শুনুন" চাপলে দোয়ার আয়াতগুলোর তালিকা চলে',
      (WidgetTester tester) async {
    final DateTime day = _dayWhere(_small);
    final Dua dua = dailyDua(day);
    final _Player p = _Player();
    final AppServices services = _audioServices(p);

    await _pump(tester, services, TodaysDuaCard(now: () => day));
    expect(find.byKey(const Key('todays-dua')), findsOneWidget);
    expect(find.text(dua.titleBn), findsOneWidget);

    await tester.tap(find.byKey(const Key('todays-dua-play')));
    await settle(tester);

    expect(p.played.length, 1);
    expect(services.audio.queueLength, dua.verseKeys.length);
  });

  testWidgets('দোয়ার সূরা অ্যাপে না থাকলে কার্ড দেখা যায় না',
      (WidgetTester tester) async {
    final DateTime day =
        _dayWhere((Dua d) => d.chapterNumber != 1 && d.chapterNumber != 112);
    await _pump(tester, makeServices(), TodaysDuaCard(now: () => day));
    expect(find.byKey(const Key('todays-dua')), findsNothing);
  });

  testWidgets('দোয়ার বিস্তারিত পাতার ▶ চাপলে দোয়া বাজে',
      (WidgetTester tester) async {
    final Dua dua = dailyDua(_dayWhere(_small));
    final _Player p = _Player();
    final AppServices services = _audioServices(p);

    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? c) =>
            AppScope(services: services, child: c!),
        home: DuaDetailScreen(dua: dua),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('dua-play')));
    await settle(tester);

    expect(p.played.length, 1);
    expect(services.audio.queueLength, dua.verseKeys.length);
  });
}