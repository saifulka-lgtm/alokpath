import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_downloader.dart';
import 'package:alokpath/features/audio/domain/ayah_numbering.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/audio/presentation/audio_storage_card.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';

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

class _Player implements AyahPlayer {
  final StreamController<AyahPlayerEvent> _c =
      StreamController<AyahPlayerEvent>.broadcast();
  final List<String> played = <String>[];

  /// true হলে ফোনের ফাইল (http নয়) বাজাতে গিয়ে ব্যর্থ হয়।
  bool rejectLocal = false;

  @override
  bool get available => true;

  @override
  Stream<AyahPlayerEvent> get events => _c.stream;

  void emit(AyahPlayerEvent e) => _c.add(e);

  @override
  Future<void> play(String url) async {
    if (rejectLocal && !url.startsWith('http')) throw Exception('ফাইল নষ্ট');
    played.add(url);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await _c.close();
  }
}

Future<bool> _ok(int n, String u) async => true;

AyahAudioController _controller(_Player p, AyahAudioCache cache) =>
    AyahAudioController(
      player: p,
      chapters: () async => _allChapters(),
      cache: cache,
    );

AyahAudioDownloader _downloader(AyahAudioCache cache) => AyahAudioDownloader(
      cache: cache,
      numbering: () async => AyahNumbering.fromChapters(_allChapters()),
    );

void main() {
  test('স্মৃতির জমা: আনা, আছে কি না, মোছা', () async {
    final MemoryAyahAudioCache c = MemoryAyahAudioCache(fetcher: _ok);
    expect(await c.localPath(5), isNull);
    expect(await c.ensure(5, 'u'), isTrue);
    expect(await c.localPath(5), isNotNull);
    expect(await c.sizeBytes(), greaterThan(0));
    await c.clear();
    expect(await c.localPath(5), isNull);
    expect(await MemoryAyahAudioCache().ensure(1, 'u'), isFalse);
  });

  test('জমা থাকা আয়াত ফোনের ফাইল থেকে বাজে, ইন্টারনেট থেকে নয়', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok)..preload(2);
    final _Player p = _Player();
    final AyahAudioController c = _controller(p, cache);

    await c.toggle('1:2');
    await pumpEventQueue();
    expect(p.played, <String>['memory:2']);
    expect(cache.fetched, isEmpty);
  });

  test('শোনা আয়াত ও পরের আয়াত জমা হয়; পরেরবার ফোনের ফাইল থেকে বাজে', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final _Player p = _Player();
    final AyahAudioController c = _controller(p, cache);

    await c.playQueue(<String>['1:1', '1:2']);
    await pumpEventQueue();
    expect(p.played.first, '$_base/1.mp3');
    expect(cache.fetched.toSet(), <int>{1, 2});

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(p.played[1], 'memory:2');
  });

  test('ফোনের ফাইল নষ্ট হলে ইন্টারনেট থেকে বাজে, ত্রুটি আসে না', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok)..preload(2);
    final _Player p = _Player()..rejectLocal = true;
    final AyahAudioController c = _controller(p, cache);

    await c.toggle('1:2');
    await pumpEventQueue();
    expect(p.played, <String>['$_base/2.mp3']);
    expect(c.phase, isNot(AudioPhase.error));
  });

  test('সূরা নামানো: সব আসে; আবার চাপলে আগেরগুলো আবার নামে না', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final AyahAudioDownloader d = _downloader(cache);
    final List<String> keys = <String>['1:1', '1:2', '1:3'];

    await d.downloadSurah('1', keys);
    expect(d.phase, DownloadPhase.done);
    expect(d.processed, 3);
    expect(cache.fetched.length, 3);
    expect(await d.cachedCount(<String>[...keys, '1:4']), 3);

    await d.downloadSurah('1', keys);
    expect(d.phase, DownloadPhase.done);
    expect(cache.fetched.length, 3);
  });

  test('সূরা নামানো: একটি না নামলে ব্যর্থ ধরা হয়, বাকিগুলো আসে', () async {
    final MemoryAyahAudioCache cache =
        MemoryAyahAudioCache(fetcher: (int n, String u) async => n != 2);
    final AyahAudioDownloader d = _downloader(cache);

    await d.downloadSurah('1', <String>['1:1', '1:2', '1:3']);
    expect(d.phase, DownloadPhase.failed);
    expect(d.done, 2);
    expect(d.failed, 1);
  });

  test('সূরা নামানো বন্ধ করা যায়', () async {
    final Completer<void> gate = Completer<void>();
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(
      fetcher: (int n, String u) async {
        await gate.future;
        return true;
      },
    );
    final AyahAudioDownloader d = _downloader(cache);

    final Future<void> run = d.downloadSurah(
      '1',
      <String>[for (int i = 1; i <= 5; i++) '1:$i'],
    );
    await pumpEventQueue();
    expect(d.running, isTrue);

    d.cancel();
    gate.complete();
    await run;
    expect(d.phase, DownloadPhase.idle);
    expect(d.processed, lessThan(5));
  });

  test('আয়াত-নম্বরের ছক না মিললে সূরা নামানো ব্যর্থ', () async {
    final AyahAudioDownloader d = AyahAudioDownloader(
      cache: MemoryAyahAudioCache(fetcher: _ok),
      numbering: () async => null,
    );
    await d.downloadSurah('1', <String>['1:1', '1:2']);
    expect(d.phase, DownloadPhase.failed);
    expect(d.failed, 2);
  });

  Future<void> pumpIn(WidgetTester tester, AppServices services, Widget home) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: home,
      ),
    );
    await settle(tester);
  }

  testWidgets('পড়ার পাতার ডাউনলোড বোতামে সূরা নামে ও চিহ্ন বদলায়',
      (WidgetTester tester) async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final _Source source = _Source();
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      audio: AyahAudioController(
        player: _Player(),
        chapters: source.chapters,
        cache: cache,
      ),
    );
    await pumpIn(
      tester,
      services,
      const ReaderScreen(
        chapter: Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
      ),
    );

    expect(find.byIcon(Icons.download_for_offline_outlined), findsOneWidget);
    await tester.tap(find.byKey(const Key('surah-download')));
    await settle(tester);
    await settle(tester);

    expect(cache.fetched.toSet(), <int>{1, 2, 3});
    expect(find.byIcon(Icons.download_done), findsOneWidget);
  });

  testWidgets('সেটিংসের "অডিও সংরক্ষণ" কার্ডে আকার দেখায় ও মুছলে জমা খালি হয়',
      (WidgetTester tester) async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok)
      ..preload(1)
      ..preload(2);
    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      audio: AyahAudioController(
        player: _Player(),
        chapters: () async => _allChapters(),
        cache: cache,
      ),
    );
    await pumpIn(
      tester,
      services,
      Scaffold(body: ListView(children: const <Widget>[AudioStorageCard()])),
    );

    expect(find.textContaining('মেগাবাইট'), findsOneWidget);
    await tester.tap(find.byKey(const Key('audio-clear')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('audio-clear-confirm')));
    await settle(tester);

    expect(await cache.localPath(1), isNull);
    expect(await cache.localPath(2), isNull);
  });

  testWidgets('অডিও চালানোর ব্যবস্থা না থাকলে সংরক্ষণ-কার্ড দেখা যায় না',
      (WidgetTester tester) async {
    await pumpIn(
      tester,
      makeServices(),
      Scaffold(body: ListView(children: const <Widget>[AudioStorageCard()])),
    );
    expect(find.byKey(const Key('audio-clear')), findsNothing);
  });
}