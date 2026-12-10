import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_numbering.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/audio_strings.dart';

import 'test_helpers.dart';

const String _base = 'https://cdn.islamic.network/quran/audio/128/ar.alafasy';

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
        for (int i = 1; i <= 3; i++)
          Verse(
            key: '$chapterNumber:$i',
            arabic: 'আরবি-$chapterNumber:$i',
            translation: 'অনুবাদ-$chapterNumber:$i',
          ),
      ];
}

class FakeAyahPlayer implements AyahPlayer {
  final StreamController<AyahPlayerEvent> _c =
      StreamController<AyahPlayerEvent>.broadcast();
  final List<String> played = <String>[];
  bool failNext = false;
  int stops = 0;

  @override
  bool get available => true;

  @override
  Stream<AyahPlayerEvent> get events => _c.stream;

  void emit(AyahPlayerEvent e) => _c.add(e);

  @override
  Future<void> play(String url) async {
    if (failNext) {
      failNext = false;
      throw Exception('চলেনি');
    }
    played.add(url);
  }

  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  Future<void> dispose() async {
    await _c.close();
  }
}

AyahAudioController _controller(FakeAyahPlayer p) => AyahAudioController(
      player: p,
      chapters: () async => _allChapters(),
    );

void main() {
  test('আয়াত-নম্বর: সঠিক হিসাব, ভুল ছকে null', () {
    expect(AyahNumbering.fromCounts(<int>[1, 2, 3]), isNull);
    expect(AyahNumbering.fromChapters(_allChapters().sublist(1)), isNull);

    final AyahNumbering n = AyahNumbering.fromChapters(_allChapters().reversed.toList())!;
    expect(n.globalNumber('1:1'), 1);
    expect(n.globalNumber('2:1'), 56);
    expect(n.globalNumber('114:21'), 6236);
    expect(n.globalNumber('114:22'), isNull);
    expect(n.globalNumber('0:1'), isNull);
    expect(n.globalNumber('1:0'), isNull);
    expect(n.globalNumber('abc'), isNull);
  });

  test('অডিওর ঠিকানার ছক ঠিক আছে', () {
    expect(ayahAudioUrl(number: 262), '$_base/262.mp3');
  });

  test('একটি আয়াত: লোড, বাজা, শেষ হলে থামা; একই বোতামে আবার চাপলে থামে', () async {
    final FakeAyahPlayer p = FakeAyahPlayer();
    final AyahAudioController c = _controller(p);

    await c.toggle('1:2');
    await pumpEventQueue();
    expect(p.played, <String>['$_base/2.mp3']);
    expect(c.phase, AudioPhase.loading);
    expect(c.currentKey, '1:2');

    p.emit(AyahPlayerEvent.playing);
    await pumpEventQueue();
    expect(c.phase, AudioPhase.playing);

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(c.phase, AudioPhase.idle);
    expect(c.currentKey, isNull);

    await c.toggle('1:3');
    await pumpEventQueue();
    p.emit(AyahPlayerEvent.playing);
    await pumpEventQueue();
    await c.toggle('1:3');
    expect(c.phase, AudioPhase.idle);
    expect(p.stops, greaterThan(0));
  });

  test('একটানা তালিকা: শেষ হলে পরেরটা বাজে, সবশেষে থামে', () async {
    final FakeAyahPlayer p = FakeAyahPlayer();
    final AyahAudioController c = _controller(p);

    await c.playQueue(<String>['1:1', '1:2', '1:3']);
    await pumpEventQueue();
    expect(p.played, <String>['$_base/1.mp3']);
    expect(c.queueLength, 3);

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(p.played.last, '$_base/2.mp3');
    expect(c.currentKey, '1:2');

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(p.played.last, '$_base/3.mp3');

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(c.phase, AudioPhase.idle);
    expect(p.played.length, 3);
  });

  test('প্লেয়ার ব্যর্থ হলে ত্রুটির বার্তা ও গণনা আসে', () async {
    final FakeAyahPlayer p = FakeAyahPlayer()..failNext = true;
    final AyahAudioController c = _controller(p);

    await c.toggle('1:1');
    await pumpEventQueue();
    expect(c.phase, AudioPhase.error);
    expect(c.errorText, AudioStrings.failed);
    expect(c.errorSerial, 1);
    expect(c.currentKey, isNull);
  });

  test('আয়াত গোনা না গেলে বাজানো হয় না, বার্তা আসে', () async {
    final FakeAyahPlayer p = FakeAyahPlayer();
    final AyahAudioController c = AyahAudioController(
      player: p,
      chapters: () async => <Chapter>[
        const Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
      ],
    );

    await c.toggle('1:1');
    await pumpEventQueue();
    expect(p.played, isEmpty);
    expect(c.phase, AudioPhase.error);
    expect(c.errorText, AudioStrings.unavailable);
  });

  test('প্লেয়ার না থাকলে কিছুই ঘটে না', () async {
    final AyahAudioController c = AyahAudioController(
      player: const NoAyahPlayer(),
      chapters: () async => _allChapters(),
    );
    expect(c.available, isFalse);
    await c.toggle('1:1');
    await c.playQueue(<String>['1:1', '1:2']);
    expect(c.phase, AudioPhase.idle);
  });

  Future<FakeAyahPlayer> pumpReader(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeAyahPlayer player = FakeAyahPlayer();
    final _Source source = _Source();
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      audio: AyahAudioController(player: player, chapters: source.chapters),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: const ReaderScreen(
          chapter: Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
        ),
      ),
    );
    await settle(tester);
    return player;
  }

  testWidgets('আয়াতের "শুনুন" বোতাম চাপলে ঠিক ফাইল চলে ও স্থিতি বদলায়',
      (WidgetTester tester) async {
    final FakeAyahPlayer player = await pumpReader(tester);
    expect(find.byKey(const Key('verse-play-1:2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('verse-play-1:2')));
    await settle(tester);
    expect(player.played, <String>['$_base/2.mp3']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    player.emit(AyahPlayerEvent.playing);
    await settle(tester);
    expect(find.byIcon(Icons.stop), findsOneWidget);
  });

  testWidgets('উপরের বোতামে পুরো সূরা শুরু হয়', (WidgetTester tester) async {
    final FakeAyahPlayer player = await pumpReader(tester);
    await tester.tap(find.byKey(const Key('surah-play')));
    await settle(tester);
    expect(player.played, <String>['$_base/1.mp3']);

    player.emit(AyahPlayerEvent.completed);
    await settle(tester);
    expect(player.played.last, '$_base/2.mp3');
  });

  testWidgets('প্লেয়ার না থাকলে শোনার বোতাম দেখানো হয় না', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: const ReaderScreen(
          chapter: Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
        ),
      ),
    );
    await settle(tester);

    expect(find.byKey(const Key('surah-play')), findsNothing);
    expect(find.byKey(const Key('verse-play-1:1')), findsNothing);
  });
}