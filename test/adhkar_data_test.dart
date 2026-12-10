import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';

void main() {
  test('বাস্তব entries.json পার্সারের নিয়ম মানে ও দোয়াগুলো আছে', () {
    final String text = File('assets/knowledge/entries.json').readAsStringSync();
    final List<KnowledgeEntry> list = parseKnowledgeEntries(text);

    expect(list.length, greaterThanOrEqualTo(30));
    for (final KnowledgeEntry e in list) {
      expect(e.sources, isNotEmpty);
      if (e.category == KnowledgeCategory.adhkar) {
        expect(e.group, isNotNull, reason: e.id);
        // যেসব এন্ট্রিতে "অর্থ:" আছে, সেগুলো দোয়া: আরবি + উচ্চারণ থাকতেই হবে।
        // শুধু হাদীস/বিবরণের এন্ট্রিতে "অর্থ:" থাকে না। hm-086 আলাদা ছাড়।
        if (e.bodyBn.contains('অর্থ:') && e.id != 'hm-086') {
          expect(e.arabic, isNotNull, reason: e.id);
          expect(e.bodyBn.contains('উচ্চারণ'), isTrue, reason: e.id);
        }
      }
    }
  });

  test('একই বিভাগের এন্ট্রি পাশাপাশি আছে (শিরোনাম দুবার আসবে না)', () {
    final String text = File('assets/knowledge/entries.json').readAsStringSync();
    final List<KnowledgeEntry> list = parseKnowledgeEntries(text);

    final Set<String> closed = <String>{};
    String? current;
    for (final KnowledgeEntry e in list) {
      final String? g = e.group;
      if (g == null || g == current) continue;
      expect(closed.contains(g), isFalse, reason: 'বিভাগ "$g" আলাদা জায়গায় ফিরে এসেছে');
      if (current != null) closed.add(current);
      current = g;
    }
  });
}