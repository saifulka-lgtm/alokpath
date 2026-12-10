import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/audio_strings.dart';

import 'test_helpers.dart';

/// ১১৪টি সূরা: প্রথম ১১৩টিতে ৫৫টি করে, শেষটিতে ২১টি আয়াত। মোট ঠিক ৬২৩৬ (পরীক্ষার ছক)।
List<Chapter> _allChapters() => <Chapter>[
      for (int n = 1; n <= 114; n++)
        Chapter(number: n, nameBn: 'সূরা $n', versesCount: n < 114 ? 55 : 21),
    ];

class _Player implements AyahPlayer {
  final StreamController<AyahPlayerEvent> _c =
      StreamController<AyahPlayerEvent>.broadcast();
  final List<String> played = <String>[];

  @override
  bool get available => true;

  @override
  Stream<AyahPlayerEvent> get events => _c.stream;

  void emit(AyahPlayerEvent e) => _c.add(e);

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

void main() {
  test('একই আয়াত পরপর ৩ বার বাজে, তারপর থামে', () async {
    final _Player p = _Player();
    final AyahAudioController c = AyahAudioController(
      player: p,
      chapters: () async => _allChapters(),
    );

    await c.playQueue(List<String>.filled(3, '1:1'));
    await pumpEventQueue();
    expect(p.played.length, 1);
    expect(c.queueLength, 3);

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(p.played.length, 2);

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(p.played.length, 3);

    p.emit(AyahPlayerEvent.completed);
    await pumpEventQueue();
    expect(c.isActive, isFalse);
    expect(p.played.toSet().length, 1);
  });

  testWidgets('আয়াতের ↻ মেনু থেকে ৩ বার বেছে নিলে ৩ বারের তালিকা চলে',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final _Player p = _Player();
    final AyahAudioController audio = AyahAudioController(
      player: p,
      chapters: () async => _allChapters(),
    );
    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      audio: audio,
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

    await tester.tap(find.byKey(const Key('verse-repeat-1:1')));
    await settle(tester);
    await tester.tap(find.text(AudioStrings.repeatTimes(3)));
    await settle(tester);

    expect(p.played.length, 1);
    expect(audio.queueLength, 3);
    expect(audio.currentKey, '1:1');
  });

  testWidgets('সূরার ↻ মেনু থেকে ৩ বার বেছে নিলে পুরো সূরা ৩ বার চলে',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final _Player p = _Player();
    final AyahAudioController audio = AyahAudioController(
      player: p,
      chapters: () async => _allChapters(),
    );
    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      audio: audio,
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

    await tester.tap(find.byKey(const Key('surah-repeat')));
    await settle(tester);
    await tester.tap(find.text(AudioStrings.repeatTimes(3)));
    await settle(tester);

    expect(p.played.length, 1);
    expect(audio.queueLength, 21); // ৭ আয়াত × ৩ বার
    expect(audio.currentKey, '1:1');
  });
}
