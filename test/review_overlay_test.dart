import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/knowledge/data/shared_prefs_review_note_store.dart';
import 'package:alokpath/features/knowledge/domain/review_note.dart';
import 'package:alokpath/features/knowledge/presentation/review_overlay.dart';

import 'test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('রিপোর্টে পুরো অ্যাপ নিয়ে সাধারণ মতামত আলাদা অংশে থাকে', () {
    final String r = buildReviewReport(
      const [],
      <String, ReviewNote>{
        'general-1': const ReviewNote(
          verdict: ReviewVerdict.fix,
          text: '[কিবলা] দিক ভুল',
        ),
      },
      date: '2026-11-05',
    );
    expect(r, contains('পুরো অ্যাপ নিয়ে মতামত:'));
    expect(r, contains('- [কিবলা] দিক ভুল'));
  });

  testWidgets('ভাসমান বোতামে চেপে মতামত লিখে জমা রাখা যায়',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: reviewNavigatorKey,
        builder: (BuildContext context, Widget? child) =>
            ReviewOverlay(child: child ?? const SizedBox.shrink()),
        home: const Scaffold(body: Center(child: Text('হোম'))),
      ),
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('review-fab')));
    await settle(tester);
    expect(find.byKey(const Key('review-sheet')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('review-place-field')), 'কিবলা');
    await tester.enterText(find.byKey(const Key('review-note-field')), 'দিক ভুল');
    await tester.tap(find.byKey(const Key('review-save')));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));

    final Map<String, ReviewNote>? all = await tester.runAsync(
      () => SharedPrefsReviewNoteStore().loadAll(),
    );
    expect(all, isNotNull);
    expect(all!.keys.any((String k) => k.startsWith('general-')), isTrue);
    expect(all.values.first.text, '[কিবলা] দিক ভুল');
  });
}