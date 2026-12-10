import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';

String _entry({String status = '', String sourceExtra = ''}) => '''
[{
  "id": "m1", "category": "masala", "title": "t", "body": "b",
  $status
  "sources": [{"title": "বই", "reference": "খণ্ড ১"$sourceExtra}]
}]
''';

void main() {
  test('স্বীকৃতি-লাইনে থাকা তথ্যগুলোই আসে, না থাকাগুলো বাদ', () {
    const KnowledgeSource full = KnowledgeSource(
      title: 'বই',
      reference: 'খণ্ড ১',
      author: 'লেখক-ক',
      translator: 'অনুবাদক-খ',
      publisher: 'প্রকাশনা-গ',
      edition: 'সংস্করণ-ঘ',
    );
    expect(
      full.citationBn,
      'বই, খণ্ড ১ · লেখক: লেখক-ক · অনুবাদ: অনুবাদক-খ · '
      'প্রকাশনা: প্রকাশনা-গ · সংস্করণ: সংস্করণ-ঘ',
    );

    const KnowledgeSource minimal =
        KnowledgeSource(title: 'বই', reference: 'খণ্ড ১', publisher: 'প্রকাশনা-গ');
    expect(minimal.citationBn, 'বই, খণ্ড ১ · প্রকাশনা: প্রকাশনা-গ');
  });

  test('পার্সার অনুবাদক, প্রকাশনা ও সংস্করণ পড়ে', () {
    final List<KnowledgeEntry> list = parseKnowledgeEntries(
      _entry(
        sourceExtra:
            ', "translator": "অনু", "publisher": "প্রকা", "edition": "সংস্ক"',
      ),
    );
    final KnowledgeSource s = list.first.sources.first;
    expect(s.translator, 'অনু');
    expect(s.publisher, 'প্রকা');
    expect(s.edition, 'সংস্ক');
  });

  test('"reviewed" হলে licenseNote ছাড়া গ্রহণ হয় না, দিলে হয়', () {
    const String reviewed =
        '"reviewStatus": "reviewed", "reviewer": "ইমাম", "reviewedOn": "2026-11-01",';
    expect(
      () => parseKnowledgeEntries(_entry(status: reviewed)),
      throwsFormatException,
    );
    final List<KnowledgeEntry> ok = parseKnowledgeEntries(
      _entry(
        status: reviewed,
        sourceExtra: ', "licenseNote": "প্রকাশকের লিখিত অনুমতি, ২০২৬-১১-০১"',
      ),
    );
    expect(ok.first.sources.first.licenseNote, isNotNull);
  });

  test('"notReviewed" এন্ট্রিতে licenseNote ছাড়াও চলে', () {
    final List<KnowledgeEntry> list = parseKnowledgeEntries(_entry());
    expect(list.length, 1);
  });
}