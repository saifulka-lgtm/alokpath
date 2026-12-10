import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_gate.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_repository.dart';
import 'package:alokpath/features/knowledge/presentation/knowledge_list_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';

import 'test_helpers.dart';

KnowledgeEntry _entry(String id, String title, {String? group, String? arabic}) {
  return KnowledgeEntry(
    id: id,
    category: KnowledgeCategory.adhkar,
    titleBn: title,
    bodyBn: 'অর্থ-$id',
    sources: const <KnowledgeSource>[
      KnowledgeSource(
        title: 'নমুনা-বই',
        reference: 'নম্বর ১',
        licenseNote: 'নমুনা-অনুমতি',
      ),
    ],
    reviewStatus: ReviewStatus.reviewed,
    reviewer: 'ইমাম',
    reviewedOn: '2026-11-01',
    arabic: arabic,
    group: group,
  );
}

Widget _app(List<KnowledgeEntry> entries) {
  final AppServices services = AppServices(
    quranSource: const SampleQuranSource(),
    bookmarks: InMemoryBookmarks(),
    progress: InMemoryProgress(),
    knowledge: MemoryKnowledgeRepository(entries),
  );
  return AppScope(
    services: services,
    child: MaterialApp(
      home: KnowledgeListScreen(
        category: KnowledgeCategory.adhkar,
        title: 'দোয়া-পরীক্ষা',
        isEnabled: (KnowledgeCategory c) => true,
      ),
    ),
  );
}

void main() {
  test('দৈনন্দিন দোয়া চালু (ইমাম সাহেবের যাচাইয়ের পর, ২০২৬-১২-০৪)', () {
    expect(isCategoryEnabled(KnowledgeCategory.adhkar), isTrue);
  });

  test('পার্সার আরবি ও বিভাগ পড়ে; না থাকলেও চলে', () {
    const String json = '''
[
  {"id":"a1","category":"adhkar","title":"ক","body":"খ","arabic":"আরবি-নমুনা",
   "group":"ঘর","sources":[{"title":"বই","reference":"১"}]},
  {"id":"a2","category":"adhkar","title":"গ","body":"ঘ",
   "sources":[{"title":"বই","reference":"২"}]}
]''';
    final List<KnowledgeEntry> list = parseKnowledgeEntries(json);
    expect(list.length, 2);
    expect(list[0].arabic, 'আরবি-নমুনা');
    expect(list[0].group, 'ঘর');
    expect(list[1].arabic, isNull);
    expect(list[1].group, isNull);
  });

  testWidgets('তালিকায় বিভাগের শিরোনাম একবারই আসে', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(<KnowledgeEntry>[
        _entry('e1', 'দোয়া-এক', group: 'বিভাগ-ক'),
        _entry('e2', 'দোয়া-দুই', group: 'বিভাগ-ক'),
        _entry('e3', 'দোয়া-তিন', group: 'বিভাগ-খ'),
      ]),
    );
    await settle(tester);

    expect(find.text('বিভাগ-ক'), findsOneWidget);
    expect(find.text('বিভাগ-খ'), findsOneWidget);
    expect(find.text('দোয়া-এক'), findsOneWidget);
    expect(find.text('দোয়া-দুই'), findsOneWidget);
    expect(find.text('দোয়া-তিন'), findsOneWidget);
  });

  testWidgets('এন্ট্রি খুললে আরবি পাঠ দেখায়', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(<KnowledgeEntry>[
        _entry('e1', 'দোয়া-এক', group: 'বিভাগ-ক', arabic: 'আরবি-নমুনা'),
      ]),
    );
    await settle(tester);

    await tester.tap(find.text('দোয়া-এক'));
    await settle(tester);

    expect(find.byKey(const Key('knowledge-arabic')), findsOneWidget);
    expect(find.text('আরবি-নমুনা'), findsOneWidget);
    expect(find.text('অর্থ-e1'), findsOneWidget);
  });

  testWidgets('আরবি না থাকলে আরবির বাক্স আসে না', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(<KnowledgeEntry>[_entry('e1', 'দোয়া-এক')]));
    await settle(tester);

    await tester.tap(find.text('দোয়া-এক'));
    await settle(tester);

    expect(find.byKey(const Key('knowledge-arabic')), findsNothing);
  });
}