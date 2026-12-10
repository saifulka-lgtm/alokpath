import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/knowledge/data/shared_prefs_review_note_store.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/review_note.dart';
import 'package:alokpath/features/knowledge/presentation/review_note_card.dart';
import 'package:alokpath/l10n/review_strings.dart';

import 'test_helpers.dart';

KnowledgeEntry _e(String id, String title) => KnowledgeEntry(
      id: id,
      category: KnowledgeCategory.adhkar,
      titleBn: title,
      bodyBn: 'লেখা',
      sources: const <KnowledgeSource>[
        KnowledgeSource(title: 'বই', reference: 'পৃ. ১'),
      ],
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('রিপোর্টে গণনা, সংশোধন ও ঠিক-আইডি থাকে', () {
    final List<KnowledgeEntry> entries = <KnowledgeEntry>[
      _e('a1', 'এক'),
      _e('a2', 'দুই'),
      _e('a3', 'তিন'),
    ];
    final Map<String, ReviewNote> notes = <String, ReviewNote>{
      'a1': const ReviewNote(verdict: ReviewVerdict.ok),
      'a2': const ReviewNote(verdict: ReviewVerdict.fix, text: 'হারাকাত ভুল'),
    };
    final String r = buildReviewReport(entries, notes, date: '2026-11-05');
    expect(r, contains('মোট 3টি'));
    expect(r, contains('ঠিক আছে 1টি'));
    expect(r, contains('সংশোধন 1টি'));
    expect(r, contains('এখনো দেখা হয়নি 1টি'));
    expect(r, contains('- a2 (দুই): হারাকাত ভুল'));
    expect(r, contains('ঠিক আছে: a1'));
  });

  test('ফোনের ভাণ্ডারে মতামত জমা থাকে ও ফেরত আসে', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPrefsReviewNoteStore s = SharedPrefsReviewNoteStore();
    await s.save('x1', const ReviewNote(verdict: ReviewVerdict.fix, text: 'ভুল'));
    await s.save('x2', const ReviewNote(verdict: ReviewVerdict.ok));
    final Map<String, ReviewNote> all = await s.loadAll();
    expect(all['x1']!.verdict, ReviewVerdict.fix);
    expect(all['x1']!.text, 'ভুল');
    expect(all['x2']!.verdict, ReviewVerdict.ok);
    await s.save('x1', null);
    expect((await s.loadAll()).containsKey('x1'), isFalse);
  });

  testWidgets('কার্ডে "সংশোধন দরকার" বেছে নোট লিখলে জমা হয়',
      (WidgetTester tester) async {
    final InMemoryReviewNoteStore store = InMemoryReviewNoteStore();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ReviewNoteCard(entryId: 'x', store: store)),
      ),
    );
    await settle(tester);

    await tester.tap(find.text(ReviewStrings.fixLabel));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'উচ্চারণ ভুল');
    await settle(tester);

    final Map<String, ReviewNote> all = await store.loadAll();
    expect(all['x']!.verdict, ReviewVerdict.fix);
    expect(all['x']!.text, 'উচ্চারণ ভুল');
  });
}