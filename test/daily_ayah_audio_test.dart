import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/daily_ayah/presentation/daily_ayah_card.dart';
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

/// ২০২৪-০১-১০ তারিখে আজকের আয়াত "৫:২" (তালিকার ১০ম, পরীক্ষার ছকে বৈধ)।
DateTime _day() => DateTime(2024, 1, 10);

Future<void> _pump(WidgetTester tester, AppServices services) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (BuildContext context, Widget? child) =>
          AppScope(services: services, child: child!),
      home: Scaffold(
        body: ListView(
          children: <Widget>[DailyAyahCard(now: _day)],
        ),
      ),
    ),
  );
  await settle(tester);
}

void main() {
  testWidgets('"শুনুন" চাপলে আজকের আয়াত বাজে', (WidgetTester tester) async {
    final _Player p = _Player();
    final _Source source = _Source();
    final AyahAudioController audio =
        AyahAudioController(player: p, chapters: source.chapters);
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      audio: audio,
    );

    await _pump(tester, services);
    expect(find.byKey(const Key('daily-ayah-play')), findsOneWidget);

    await tester.tap(find.byKey(const Key('daily-ayah-play')));
    await settle(tester);

    expect(p.played.length, 1);
    expect(audio.currentKey, '5:2');
  });

  testWidgets('অডিও চালানোর ব্যবস্থা না থাকলে "শুনুন" বোতাম দেখা যায় না',
      (WidgetTester tester) async {
    final _Source source = _Source();
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );

    await _pump(tester, services);
    expect(find.byKey(const Key('daily-ayah')), findsOneWidget);
    expect(find.byKey(const Key('daily-ayah-play')), findsNothing);
  });
}