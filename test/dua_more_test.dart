import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/features/dua/data/dua_data.dart';
import 'package:alokpath/features/dua/data/dua_data_more.dart';
import 'package:alokpath/features/dua/data/istighfar_data.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/dua_strings.dart';

import 'test_helpers.dart';

/// আসল Tanzil ফাইল থেকে আয়াতের কী-র সেট ("সূরা:আয়াত")।
Set<String> _realVerseKeys(String path) {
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

  final List<Dua> all = <Dua>[...kDuas, ...kMoreDuas, ...kIstighfar];

  test('সংখ্যা: আগের ৮ + নতুন ২৮ + ইস্তেগফার ১০', () {
    expect(kDuas.length, 8);
    expect(kMoreDuas.length, 28);
    expect(kIstighfar.length, 10);
  });

  test('সব id ও শিরোনাম অনন্য', () {
    expect(all.map((Dua d) => d.id).toSet().length, all.length);
    expect(all.map((Dua d) => d.titleBn).toSet().length, all.length);
  });

  test('সব এন্ট্রি "পর্যালোচিত নয়" এবং কী ঠিক গঠনে', () {
    for (final Dua d in all) {
      expect(d.reviewStatus, ReviewStatus.notReviewed, reason: d.id);
      expect(d.chapterNumber, inInclusiveRange(1, 114), reason: d.id);
      expect(d.verseNumber, greaterThan(0), reason: d.id);
    }
  });

  test('নতুন তালিকায় আগের ৮টির কোনো আয়াত পুনরাবৃত্ত নেই', () {
    final Set<String> old = kDuas.map((Dua d) => d.verseKey).toSet();
    for (final Dua d in <Dua>[...kMoreDuas, ...kIstighfar]) {
      expect(old.contains(d.verseKey), isFalse, reason: d.id);
    }
  });

  test('প্রতিটি আয়াত-কী আসল আরবি ও বাংলা ফাইলে আছে', () {
    final Set<String> ar = _realVerseKeys('assets/quran/quran_ar.txt');
    final Set<String> bn = _realVerseKeys('assets/quran/quran_bn.txt');
    expect(ar.length, 6236);
    expect(bn.length, 6236);
    for (final Dua d in all) {
      expect(ar.contains(d.verseKey), isTrue, reason: '${d.id} আরবিতে নেই');
      expect(bn.contains(d.verseKey), isTrue, reason: '${d.id} বাংলায় নেই');
    }
  });

  testWidgets('দোয়া ট্যাবে ইস্তেগফার বিভাগ আছে ও খুললে "পর্যালোচিত নয়" দেখায়',
      (WidgetTester tester) async {
    // লম্বা পর্দা, যাতে পুরো তালিকা স্ক্রল ছাড়াই সাজানো থাকে।
    tester.view.physicalSize = const Size(800, 7000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AlokpathApp(services: makeServices()));
    await settle(tester);

    await tester.tap(navLabel(AppStrings.tabDua).first);
    await settle(tester);

    expect(find.text(DuaStrings.sectionIstighfar), findsOneWidget);

    final Finder item = find.text(kIstighfar.first.titleBn);
    expect(item, findsOneWidget);
    await tester.tap(item);
    await settle(tester);

    expect(
      find.text('${AppStrings.reviewLabel}: ${AppStrings.reviewNone}'),
      findsOneWidget,
    );
    expect(find.text(AppStrings.partialNote), findsOneWidget);
  });
}