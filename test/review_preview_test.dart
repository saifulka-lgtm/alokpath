import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_gate.dart';

void main() {
  test('সাধারণ বিল্ডে প্রিভিউ বন্ধ, দোয়া বিভাগ চালু, কিন্তু অপর্যালোচিত এন্ট্রি দেখা যায় না', () {
    expect(FeatureFlags.reviewPreview, isFalse);
    expect(FeatureFlags.adhkar, isTrue);

    const KnowledgeEntry unreviewed = KnowledgeEntry(
      id: 'u1',
      category: KnowledgeCategory.adhkar,
      titleBn: 'শিরোনাম',
      bodyBn: 'লেখা',
      sources: <KnowledgeSource>[
        KnowledgeSource(title: 'বই', reference: 'পৃ. ১'),
      ],
      reviewStatus: ReviewStatus.notReviewed,
    );
    final List<KnowledgeEntry> shown = visibleEntries(
      const <KnowledgeEntry>[unreviewed],
    );
    expect(shown, isEmpty);
    expect(isCategoryEnabled(KnowledgeCategory.adhkar), isTrue);
  });

  test('যাচাই হওয়া দোয়া সাধারণ বিল্ডে দেখা যায়', () {
    const KnowledgeEntry reviewed = KnowledgeEntry(
      id: 'r1',
      category: KnowledgeCategory.adhkar,
      titleBn: 'শিরোনাম',
      bodyBn: 'লেখা',
      sources: <KnowledgeSource>[
        KnowledgeSource(title: 'বই', reference: 'পৃ. ১', licenseNote: 'নোট'),
      ],
      reviewStatus: ReviewStatus.reviewed,
      reviewer: 'ইমাম',
      reviewedOn: '2026-12-04',
    );
    final List<KnowledgeEntry> shown = visibleEntries(
      const <KnowledgeEntry>[reviewed],
    );
    expect(shown.length, 1);
  });

  test('মাসআলা, হাদিস, যাকাত ও শেখা এখনো বন্ধ', () {
    expect(FeatureFlags.masala, isFalse);
    expect(FeatureFlags.hadith, isFalse);
    expect(FeatureFlags.zakat, isFalse);
    expect(FeatureFlags.learning, isFalse);
  });
}