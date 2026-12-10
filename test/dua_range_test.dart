import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/dua/data/dua_data.dart';
import 'package:alokpath/features/dua/data/dua_data_more.dart';
import 'package:alokpath/features/dua/data/dua_data_ranges.dart';
import 'package:alokpath/features/dua/data/istighfar_data.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/dua/presentation/dua_screen.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

/// সূরা ২০-এর ২৫–২৮ আয়াত আছে এমন নকল উৎস।
class RangeFakeSource implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => <Chapter>[];

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    if (chapterNumber == 20) {
      return const <Verse>[
        Verse(key: '20:25', arabic: 'نص ٢٥', translation: 'অনুবাদ-পঁচিশ'),
        Verse(key: '20:26', arabic: 'نص ٢٦', translation: 'অনুবাদ-ছাব্বিশ'),
        Verse(key: '20:27', arabic: 'نص ٢٧', translation: 'অনুবাদ-সাতাশ'),
        Verse(key: '20:28', arabic: 'نص ٢٨', translation: 'অনুবাদ-আটাশ'),
        Verse(key: '20:29', arabic: 'نص ٢٩', translation: 'অনুবাদ-উনত্রিশ'),
      ];
    }
    return <Verse>[];
  }
}

Set<String> _realKeys(String path) {
  final Set<String> keys = <String>{};
  for (final String line in File(path).readAsLinesSync()) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final List<String> parts = line.split('|');
    if (parts.length < 3) continue;
    keys.add('${int.parse(parts[0])}:${int.parse(parts[1])}');
  }
  return keys;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  final List<Dua> all = <Dua>[
    ...kDuas,
    ...kMoreDuas,
    ...kRangeDuas,
    ...kIstighfar,
  ];

  test('পরিসীমার দোয়া: ২টি, সব "পর্যালোচিত নয়", শেষ আয়াত প্রথমের পরে', () {
    expect(kRangeDuas.length, 2);
    for (final Dua d in kRangeDuas) {
      expect(d.reviewStatus, ReviewStatus.notReviewed, reason: d.id);
      expect(d.isRange, isTrue, reason: d.id);
      expect(d.endVerseNumber!, greaterThan(d.verseNumber), reason: d.id);
    }
  });

  test('সব তালিকা মিলিয়ে id ও শিরোনাম অনন্য', () {
    expect(all.map((Dua d) => d.id).toSet().length, all.length);
    expect(all.map((Dua d) => d.titleBn).toSet().length, all.length);
  });

  test('verseKeys ও referenceBn: একক ও পরিসীমা দুই ক্ষেত্রেই ঠিক', () {
    expect(kDuas.first.verseKeys, <String>['2:201']);
    expect(kDuas.first.referenceBn, 'সূরা আল-বাকারা (২), আয়াত ২০১');

    final Dua musa = kRangeDuas.first;
    expect(musa.verseKeys, <String>['20:25', '20:26', '20:27', '20:28']);
    expect(musa.referenceBn, 'সূরা ত্ব-হা (২০), আয়াত ২৫–২৮');
  });

  test('পরিসীমার প্রতিটি আয়াত আসল আরবি ও বাংলা ফাইলে আছে', () {
    final Set<String> ar = _realKeys('assets/quran/quran_ar.txt');
    final Set<String> bn = _realKeys('assets/quran/quran_bn.txt');
    for (final Dua d in kRangeDuas) {
      for (final String key in d.verseKeys) {
        expect(ar.contains(key), isTrue, reason: '${d.id} $key আরবিতে নেই');
        expect(bn.contains(key), isTrue, reason: '${d.id} $key বাংলায় নেই');
      }
    }
  });

  testWidgets('পরিসীমার দোয়া খুললে ঠিক ৪টি আয়াত দেখায়, পঞ্চম নয়',
      (WidgetTester tester) async {
    final AppServices services = AppServices(
      quranSource: RangeFakeSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );
    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabDua).first);
    await settle(tester);

    final Finder scrollable = find
        .descendant(
          of: find.byType(DuaScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final Finder item = find.text(kRangeDuas.first.titleBn);
    await tester.scrollUntilVisible(item, 300, scrollable: scrollable);
    await tester.tap(item);
    await settle(tester);

    expect(find.text('অনুবাদ-পঁচিশ'), findsOneWidget);
    expect(find.text('অনুবাদ-ছাব্বিশ'), findsOneWidget);
    expect(find.text('অনুবাদ-সাতাশ'), findsOneWidget);
    expect(find.text('অনুবাদ-আটাশ'), findsOneWidget);
    expect(find.text('অনুবাদ-উনত্রিশ'), findsNothing);
    expect(find.text('সূরা ত্ব-হা (২০), আয়াত ২৫–২৮'), findsOneWidget);
  });
}