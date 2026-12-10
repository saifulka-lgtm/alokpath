import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/quran/data/asset_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/app_strings.dart';

import 'test_helpers.dart';

// পরীক্ষার ফিক্সচার: "بسم الله الرحمن الرحيم" (হরকত ছাড়া), আসল ফাইল নয়।
const String _bism =
    '\u0628\u0633\u0645 \u0627\u0644\u0644\u0647 \u0627\u0644\u0631\u062D\u0645\u0646 \u0627\u0644\u0631\u062D\u064A\u0645';

const String _bnFatiha = 'প্রথম আয়াতের অনুবাদ';

TextLoader _loaderOf(String ar, String bn) {
  return (String path) async => path.endsWith('ar.txt') ? ar : bn;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('বিসমিল্লাহ আলাদা করা', () {
    final String ar = '1|1|$_bism\n2|1|$_bism XYZ\n2|2|DDD\n9|1|$_bism EEE\n';
    final String bn = '1|1|$_bnFatiha\n2|1|আলিফ\n';

    test('অন্য সূরার ১ম আয়াত থেকে আলাদা হয়ে শিরোনামে যায়', () async {
      final AssetQuranSource s = AssetQuranSource(loader: _loaderOf(ar, bn));
      final List<Chapter> chapters = await s.chapters();
      final Chapter two = chapters.firstWhere((Chapter c) => c.number == 2);

      expect(two.bismillah, isNotNull);
      expect(two.bismillah!.arabic, _bism);
      expect(two.bismillah!.translation, _bnFatiha);

      final List<Verse> v = await s.verses(2);
      expect(v.first.arabic, 'XYZ');
      expect(v.first.key, '2:1');
      expect(v.first.translation, 'আলিফ');
      expect(two.versesCount, 2);
    });

    test('ফাতিহা ও তাওবায় কিছু বদলায় না', () async {
      final AssetQuranSource s = AssetQuranSource(loader: _loaderOf(ar, bn));
      final List<Chapter> chapters = await s.chapters();

      final Chapter one = chapters.firstWhere((Chapter c) => c.number == 1);
      final Chapter nine = chapters.firstWhere((Chapter c) => c.number == 9);
      expect(one.bismillah, isNull);
      expect(nine.bismillah, isNull);
      expect((await s.verses(1)).first.arabic, _bism);
      expect((await s.verses(9)).first.arabic, '$_bism EEE');
    });

    test('শুরু না মিললে লেখা অক্ষত, শিরোনাম নেই', () async {
      final AssetQuranSource s = AssetQuranSource(
        loader: _loaderOf('1|1|$_bism\n2|1|OTHER words here more\n', bn),
      );
      final Chapter two =
          (await s.chapters()).firstWhere((Chapter c) => c.number == 2);
      expect(two.bismillah, isNull);
      expect((await s.verses(2)).first.arabic, 'OTHER words here more');
    });

    test('১ম আয়াত শুধু বিসমিল্লাহ হলে কাটা হয় না', () async {
      final AssetQuranSource s = AssetQuranSource(
        loader: _loaderOf('1|1|$_bism\n2|1|$_bism\n', bn),
      );
      final Chapter two =
          (await s.chapters()).firstWhere((Chapter c) => c.number == 2);
      expect(two.bismillah, isNull);
      expect((await s.verses(2)).first.arabic, _bism);
    });
  });

  testWidgets('রিডারে সূরার মাথায় বিসমিল্লাহ-কার্ড দেখায়', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AssetQuranSource source = AssetQuranSource(
      loader: _loaderOf(
        '1|1|$_bism\n2|1|$_bism XYZ\n2|2|DDD\n',
        '1|1|$_bnFatiha\n2|1|আলিফ\n',
      ),
    );
    final AppServices services = AppServices(
      quranSource: source,
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
    );

    await tester.pumpWidget(AlokpathApp(services: services));
    await settle(tester);
    await tester.tap(navLabel(AppStrings.tabQuran).first);
    await settle(tester);
    await tester.tap(find.text('আল-বাকারা'));
    await settle(tester);

    expect(find.text(_bism), findsOneWidget);
    expect(find.text(_bnFatiha), findsOneWidget);
    expect(find.text('XYZ'), findsOneWidget);
  });
}