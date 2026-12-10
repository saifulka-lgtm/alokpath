import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_gate.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_repository.dart';
import 'package:alokpath/features/knowledge/presentation/knowledge_list_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/l10n/islam_learn_strings.dart';

import 'test_helpers.dart';

const KnowledgeEntry _reviewed = KnowledgeEntry(
  id: 'l1',
  category: KnowledgeCategory.learning,
  titleBn: 'শেখা-পর্যালোচিত',
  bodyBn: 'লেখা',
  sources: <KnowledgeSource>[KnowledgeSource(title: 'বই', reference: '১')],
  reviewStatus: ReviewStatus.reviewed,
  reviewer: 'ইমাম',
  reviewedOn: '2026-11-01',
);

const KnowledgeEntry _draft = KnowledgeEntry(
  id: 'l2',
  category: KnowledgeCategory.learning,
  titleBn: 'শেখা-খসড়া',
  bodyBn: 'লেখা',
  sources: <KnowledgeSource>[KnowledgeSource(title: 'বই', reference: '১')],
);

void main() {
  test('"ইসলাম শিখুন" এখনো বন্ধ; দোয়া চালু', () {
    expect(FeatureFlags.learning, isFalse);
    expect(isCategoryEnabled(KnowledgeCategory.learning), isFalse);
    expect(isCategoryEnabled(KnowledgeCategory.adhkar), isTrue);
  });

  test('সুইচ বন্ধ থাকলে পর্যালোচিত শেখার এন্ট্রিও দেখানো হয় না', () {
    expect(visibleEntries(<KnowledgeEntry>[_reviewed]), isEmpty);
  });

  testWidgets('সুইচ চালু ধরলে শুধু পর্যালোচিত শেখার এন্ট্রি দেখায়',
      (WidgetTester tester) async {
    final AppServices services = AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      knowledge: MemoryKnowledgeRepository(<KnowledgeEntry>[_reviewed, _draft]),
    );

    await tester.pumpWidget(
      AppScope(
        services: services,
        child: MaterialApp(
          home: KnowledgeListScreen(
            category: KnowledgeCategory.learning,
            title: IslamLearnStrings.title,
            isEnabled: (KnowledgeCategory c) => true,
          ),
        ),
      ),
    );
    await settle(tester);

    expect(find.text('শেখা-পর্যালোচিত'), findsOneWidget);
    expect(find.text('শেখা-খসড়া'), findsNothing);
  });
}