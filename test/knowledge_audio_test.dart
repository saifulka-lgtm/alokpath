import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_controller.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/presentation/knowledge_detail_screen.dart';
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

const KnowledgeEntry _quranEntry = KnowledgeEntry(
  id: 'q1',
  category: KnowledgeCategory.adhkar,
  titleBn: 'আয়াতুল কুরসী',
  bodyBn: 'লেখা',
  arabic: 'اللَّهُ لَا إِلَهَ إِلَّا هُوَ',
  quranKeys: <String>['2:50'],
  sources: <KnowledgeSource>[
    KnowledgeSource(title: 'বই', reference: 'পৃ. ১'),
  ],
);

const KnowledgeEntry _plainEntry = KnowledgeEntry(
  id: 'p1',
  category: KnowledgeCategory.adhkar,
  titleBn: 'সাধারণ দোয়া',
  bodyBn: 'লেখা',
  sources: <KnowledgeSource>[
    KnowledgeSource(title: 'বই', reference: 'পৃ. ১'),
  ],
);

Future<_Player> _pump(WidgetTester tester, KnowledgeEntry entry) async {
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
      home: KnowledgeDetailScreen(entry: entry),
    ),
  );
  await settle(tester);
  return p;
}

void main() {
  testWidgets('কুরআনের আয়াতের এন্ট্রিতে শুনুন বাটন আছে ও চালায়',
      (WidgetTester tester) async {
    final _Player p = await _pump(tester, _quranEntry);
    expect(find.byKey(const Key('knowledge-play')), findsOneWidget);
    await tester.tap(find.byKey(const Key('knowledge-play')));
    await settle(tester);
    expect(p.played.length, 1);
  });

  testWidgets('বারবার শুনুন: ৩ বার বেছে নিলে ৩ বারের তালিকা চলে',
      (WidgetTester tester) async {
    final _Player p = await _pump(tester, _quranEntry);
    await tester.tap(find.byKey(const Key('knowledge-repeat')));
    await settle(tester);
    await tester.tap(find.text(AudioStrings.repeatTimes(3)));
    await settle(tester);
    expect(p.played.length, 1);
    final AppServices services = AppScope.of(
      tester.element(find.byKey(const Key('knowledge-play'))),
    );
    expect(services.audio.queueLength, 3);
  });

  testWidgets('সাধারণ হাদীসের দোয়ায় শোনার বাটন নেই', (WidgetTester tester) async {
    await _pump(tester, _plainEntry);
    expect(find.byKey(const Key('knowledge-play')), findsNothing);
    expect(find.byKey(const Key('knowledge-repeat')), findsNothing);
  });

  test('বাস্তব entries.json-এ quranKeys ঠিক ধরনের', () {
    final List<KnowledgeEntry> list = parseKnowledgeEntries(
      File('assets/knowledge/entries.json').readAsStringSync(),
    );
    final Iterable<KnowledgeEntry> withKeys =
        list.where((KnowledgeEntry e) => e.quranKeys.isNotEmpty);
    expect(withKeys.length, greaterThanOrEqualTo(10));
    for (final KnowledgeEntry e in withKeys) {
      expect(e.arabic, isNotNull, reason: e.id);
    }
    final KnowledgeEntry kahf =
        list.firstWhere((KnowledgeEntry e) => e.id == 'hm-174');
    expect(kahf.quranKeys.length, 10);
    expect(kahf.quranKeys.first, '18:1');
  });
}