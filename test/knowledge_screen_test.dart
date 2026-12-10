import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/data/asset_knowledge_repository.dart';
import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_gate.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_repository.dart';
import 'package:alokpath/features/knowledge/presentation/knowledge_list_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/l10n/knowledge_screen_strings.dart';
import 'package:alokpath/l10n/knowledge_strings.dart';

import 'test_helpers.dart';

const KnowledgeEntry _reviewed = KnowledgeEntry(
  id: 'r1',
  category: KnowledgeCategory.masala,
  titleBn: 'শিরোনাম-ক',
  bodyBn: 'মূল-লেখা-ক',
  sources: <KnowledgeSource>[
    KnowledgeSource(
      title: 'বই-ক',
      reference: 'খণ্ড ১',
      publisher: 'প্রকা',
      licenseNote: 'অনুমতি-নোট',
    ),
  ],
  reviewStatus: ReviewStatus.reviewed,
  reviewer: 'ইমাম',
  reviewedOn: '2026-11-01',
);

const KnowledgeEntry _unreviewed = KnowledgeEntry(
  id: 'u1',
  category: KnowledgeCategory.masala,
  titleBn: 'শিরোনাম-অপর্যালোচিত',
  bodyBn: 'লেখা',
  sources: <KnowledgeSource>[KnowledgeSource(title: 'বই', reference: '১')],
);

const KnowledgeEntry _otherCategory = KnowledgeEntry(
  id: 'h1',
  category: KnowledgeCategory.hadith,
  titleBn: 'শিরোনাম-হাদিস',
  bodyBn: 'লেখা',
  sources: <KnowledgeSource>[KnowledgeSource(title: 'বই', reference: '১')],
  reviewStatus: ReviewStatus.reviewed,
  reviewer: 'ইমাম',
  reviewedOn: '2026-11-01',
);

AppServices _services(KnowledgeRepository repo) {
  return AppServices(
    quranSource: const SampleQuranSource(),
    bookmarks: InMemoryBookmarks(),
    progress: InMemoryProgress(),
    knowledge: repo,
  );
}

Widget _app(AppServices services) {
  return AppScope(
    services: services,
    child: MaterialApp(
      home: KnowledgeListScreen(
        category: KnowledgeCategory.masala,
        title: 'মাসআলা-পরীক্ষা',
        isEnabled: (KnowledgeCategory c) => true,
      ),
    ),
  );
}

void main() {
  testWidgets('কিছু না থাকলে "এখনো কোনো লেখা নেই" দেখায়', (WidgetTester tester) async {
    await tester.pumpWidget(_app(_services(const EmptyKnowledgeRepository())));
    await settle(tester);

    expect(find.text(KnowledgeScreenStrings.emptyTitle), findsOneWidget);
    expect(find.text(KnowledgeScreenStrings.emptyBody), findsOneWidget);
  });

  testWidgets('শুধু পর্যালোচিত ও নিজ বিভাগের এন্ট্রি দেখায়', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        _services(
          MemoryKnowledgeRepository(<KnowledgeEntry>[
            _reviewed,
            _unreviewed,
            _otherCategory,
          ]),
        ),
      ),
    );
    await settle(tester);

    expect(find.text('শিরোনাম-ক'), findsOneWidget);
    expect(find.text('শিরোনাম-অপর্যালোচিত'), findsNothing);
    expect(find.text('শিরোনাম-হাদিস'), findsNothing);
    expect(find.text(KnowledgeScreenStrings.emptyTitle), findsNothing);
  });

  testWidgets('এন্ট্রি খুললে লেখা, উৎস-স্বীকৃতি, অনুমতি ও পর্যালোচক দেখায়',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(_services(MemoryKnowledgeRepository(<KnowledgeEntry>[_reviewed]))),
    );
    await settle(tester);

    await tester.tap(find.text('শিরোনাম-ক'));
    await settle(tester);

    expect(find.text('মূল-লেখা-ক'), findsOneWidget);
    expect(find.text('বই-ক, খণ্ড ১ · প্রকাশনা: প্রকা'), findsOneWidget);
    expect(find.text('${KnowledgeStrings.license}: অনুমতি-নোট'), findsOneWidget);
    expect(
      find.text(KnowledgeScreenStrings.reviewedBy('ইমাম', '২০২৬-১১-০১')),
      findsOneWidget,
    );
  });

  test('অ্যাসেট-উৎস সঠিক JSON থেকে এন্ট্রি পড়ে', () async {
    final AssetKnowledgeRepository repo = AssetKnowledgeRepository(
      loader: (String path) async =>
          '[{"id":"a","category":"hadith","title":"t","body":"b",'
          '"sources":[{"title":"x","reference":"y"}]}]',
    );
    final List<KnowledgeEntry> list = await repo.load();
    expect(list.length, 1);
    expect(list.first.category, KnowledgeCategory.hadith);
  });

  test('অ্যাসেট-উৎস ফাইল না থাকলে বা JSON ভুল হলে খালি তালিকা দেয়', () async {
    final AssetKnowledgeRepository missing = AssetKnowledgeRepository(
      loader: (String path) async => throw Exception('নেই'),
    );
    expect(await missing.load(), isEmpty);

    final AssetKnowledgeRepository broken = AssetKnowledgeRepository(
      loader: (String path) async => '{oops',
    );
    expect(await broken.load(), isEmpty);
  });

  test('প্রকল্পের আসল entries.json বৈধ এবং অপর্যালোচিত কিছুই ব্যবহারকারীকে দেখায় না', () {
    final String text = File('assets/knowledge/entries.json').readAsStringSync();
    final List<KnowledgeEntry> all = parseKnowledgeEntries(text);

    // সব বিভাগ চালু ধরলেও অপর্যালোচিত এন্ট্রি কখনো দেখানো যাবে না।
    final List<KnowledgeEntry> shown = visibleEntries(
      all,
      isEnabled: (KnowledgeCategory c) => true,
    );
    expect(
      shown.every((KnowledgeEntry e) => e.reviewStatus == ReviewStatus.reviewed),
      isTrue,
    );
    expect(
      shown.length,
      all.where((KnowledgeEntry e) => e.reviewStatus == ReviewStatus.reviewed).length,
    );
  });

    test('AppServices-এর ডিফল্ট জ্ঞান-উৎসে অপর্যালোচিত কিছুই দেখা যায় না', () async {
    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
    final List<KnowledgeEntry> all = await services.knowledge.load();
    final List<KnowledgeEntry> shown = visibleEntries(
      all,
      isEnabled: (KnowledgeCategory c) => true,
    );
    expect(
      shown.every((KnowledgeEntry e) => e.reviewStatus == ReviewStatus.reviewed),
      isTrue,
    );
  });
  }