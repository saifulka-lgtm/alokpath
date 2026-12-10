import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/dua/presentation/dua_detail_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/audio_strings.dart';

import 'test_helpers.dart';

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
  testWidgets('দোয়ার পাতায় শুনুন ও বারবার শুনুন বাটন আছে, ৩ বার বাছলে ৩ বারের তালিকা চলে',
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

    // নমুনা কুরআন-উৎসে সূরা ১-এর আয়াত আছে; ১:১ দিয়ে পরীক্ষা।
      const Dua dua = Dua(
      id: 'test-1',
      titleBn: 'পরীক্ষার দোয়া',
      verseKey: '1:1',
    );

    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: const DuaDetailScreen(dua: dua),
      ),
    );
    await settle(tester);

    expect(find.byKey(const Key('dua-listen')), findsOneWidget);
    expect(find.byKey(const Key('dua-repeat')), findsOneWidget);

    await tester.tap(find.byKey(const Key('dua-repeat')));
    await settle(tester);
    await tester.tap(find.text(AudioStrings.repeatTimes(3)));
    await settle(tester);

    expect(p.played.length, 1);
    expect(audio.queueLength, 3);
  });
}