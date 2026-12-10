import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_gate.dart';

const String _okEntry = '''
{
  "id": "m1",
  "category": "masala",
  "title": "শিরোনাম",
  "body": "লেখা",
  "sources": [{"title": "বই", "reference": "পৃ. ১"}]
}
''';

String _list(List<String> items) => '[${items.join(',')}]';

void main() {
  test('বৈধ এন্ট্রি পড়া যায়; ডিফল্ট "পর্যালোচিত নয়"', () {
    final List<KnowledgeEntry> list = parseKnowledgeEntries(_list(<String>[_okEntry]));
    expect(list.length, 1);
    expect(list.first.category, KnowledgeCategory.masala);
    expect(list.first.reviewStatus, ReviewStatus.notReviewed);
    expect(list.first.sources.first.reference, 'পৃ. ১');
  });

  test('উৎস না থাকলে বা ফাঁকা হলে ত্রুটি', () {
    const String noSources =
        '{"id":"a","category":"masala","title":"t","body":"b","sources":[]}';
    expect(() => parseKnowledgeEntries(_list(<String>[noSources])),
        throwsFormatException);
    const String noKey = '{"id":"a","category":"masala","title":"t","body":"b"}';
    expect(() => parseKnowledgeEntries(_list(<String>[noKey])),
        throwsFormatException);
  });

  test('অজানা বিভাগ বা অজানা স্ট্যাটাস হলে ত্রুটি', () {
    const String badCat =
        '{"id":"a","category":"xyz","title":"t","body":"b","sources":[{"title":"x","reference":"y"}]}';
    expect(() => parseKnowledgeEntries(_list(<String>[badCat])),
        throwsFormatException);
    const String badStatus =
        '{"id":"a","category":"masala","title":"t","body":"b","reviewStatus":"ok","sources":[{"title":"x","reference":"y"}]}';
    expect(() => parseKnowledgeEntries(_list(<String>[badStatus])),
        throwsFormatException);
  });

  test('"reviewed" দিতে হলে পর্যালোচক ও সঠিক তারিখ লাগে', () {
    const String noReviewer =
        '{"id":"a","category":"masala","title":"t","body":"b","reviewStatus":"reviewed","reviewedOn":"2026-11-01","sources":[{"title":"x","reference":"y","licenseNote":"অনুমতি"}]}';
    expect(() => parseKnowledgeEntries(_list(<String>[noReviewer])),
        throwsFormatException);
    const String badDate =
        '{"id":"a","category":"masala","title":"t","body":"b","reviewStatus":"reviewed","reviewer":"ইমাম","reviewedOn":"১/১/২৬","sources":[{"title":"x","reference":"y","licenseNote":"অনুমতি"}]}';
    expect(() => parseKnowledgeEntries(_list(<String>[badDate])),
        throwsFormatException);
    const String good =
        '{"id":"a","category":"masala","title":"t","body":"b","reviewStatus":"reviewed","reviewer":"ইমাম","reviewedOn":"2026-11-01","sources":[{"title":"x","reference":"y","licenseNote":"অনুমতি"}]}';
    final List<KnowledgeEntry> list = parseKnowledgeEntries(_list(<String>[good]));
    expect(list.first.reviewStatus, ReviewStatus.reviewed);
    expect(list.first.reviewer, 'ইমাম');
    expect(list.first.reviewedOn, '2026-11-01');
  });

  test('একই id দুবার থাকলে ত্রুটি', () {
    expect(() => parseKnowledgeEntries(_list(<String>[_okEntry, _okEntry])),
        throwsFormatException);
  });

  test('ভাঙা JSON বা তালিকা নয় এমন JSON হলে ত্রুটি', () {
    expect(() => parseKnowledgeEntries('{oops'), throwsFormatException);
    expect(() => parseKnowledgeEntries('{}'), throwsFormatException);
  });

  test('দেখানো যাবে শুধু পর্যালোচিত ও চালু বিভাগের এন্ট্রি', () {
    const List<KnowledgeSource> src = <KnowledgeSource>[
      KnowledgeSource(title: 'বই', reference: '১'),
    ];
    const KnowledgeEntry reviewedMasala = KnowledgeEntry(
      id: 'r1',
      category: KnowledgeCategory.masala,
      titleBn: 't',
      bodyBn: 'b',
      sources: src,
      reviewStatus: ReviewStatus.reviewed,
      reviewer: 'ইমাম',
      reviewedOn: '2026-11-01',
    );
    const KnowledgeEntry unreviewedMasala = KnowledgeEntry(
      id: 'u1',
      category: KnowledgeCategory.masala,
      titleBn: 't',
      bodyBn: 'b',
      sources: src,
    );
    const KnowledgeEntry reviewedHadith = KnowledgeEntry(
      id: 'r2',
      category: KnowledgeCategory.hadith,
      titleBn: 't',
      bodyBn: 'b',
      sources: src,
      reviewStatus: ReviewStatus.reviewed,
      reviewer: 'ইমাম',
      reviewedOn: '2026-11-01',
    );
    const List<KnowledgeEntry> all = <KnowledgeEntry>[
      reviewedMasala,
      unreviewedMasala,
      reviewedHadith,
    ];

    final List<KnowledgeEntry> onlyMasala = visibleEntries(
      all,
      isEnabled: (KnowledgeCategory c) => c == KnowledgeCategory.masala,
    );
    expect(onlyMasala.map((KnowledgeEntry e) => e.id).toList(), <String>['r1']);

    expect(visibleEntries(all, isEnabled: (KnowledgeCategory c) => false), isEmpty);
  });

  test('আসল ফ্ল্যাগ বন্ধ থাকায় এখন কিছুই দেখানো হয় না', () {
    const KnowledgeEntry e = KnowledgeEntry(
      id: 'r1',
      category: KnowledgeCategory.masala,
      titleBn: 't',
      bodyBn: 'b',
      sources: <KnowledgeSource>[KnowledgeSource(title: 'বই', reference: '১')],
      reviewStatus: ReviewStatus.reviewed,
      reviewer: 'ইমাম',
      reviewedOn: '2026-11-01',
    );
    expect(visibleEntries(<KnowledgeEntry>[e]), isEmpty);
  });

  test('আলেমদের জন্য টেমপ্লেট ফাইল বৈধ থাকে', () {
    final String text = File('docs/knowledge_template.json').readAsStringSync();
    final List<KnowledgeEntry> list = parseKnowledgeEntries(text);
    expect(list.length, 1);
    expect(list.first.reviewStatus, ReviewStatus.notReviewed);
  });
}