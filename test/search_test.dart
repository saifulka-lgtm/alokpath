import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/quran_source.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/features/search/domain/quran_search_index.dart';
import 'package:alokpath/features/search/domain/search_text.dart';
import 'package:alokpath/features/search/presentation/quran_search_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/search_strings.dart';

import 'test_helpers.dart';

// পরীক্ষার জন্য বানানো আরবি শব্দ (কুরআনের লেখা নয়)।
// হরকতসহ "العلم نور" ও "أحمد", হরকত ছাড়া শব্দগুলো।
const String _ilmWithMarks = '\u0627\u0644\u0652\u0639\u0650\u0644\u0652\u0645\u064F'; // الْعِلْمُ
const String _nurWithMarks = '\u0646\u064F\u0648\u0631\u064C'; // نُورٌ
const String _ahmadWithMarks = '\u0623\u064E\u062D\u0652\u0645\u064E\u062F'; // أَحْمَد
const String _ilmPlain = '\u0639\u0644\u0645'; // علم
const String _alIlmPlain = '\u0627\u0644\u0639\u0644\u0645'; // العلم
const String _ahmadPlain = '\u0627\u062D\u0645\u062F'; // احمد
const String _nurPlain = '\u0646\u0648\u0631'; // نور
const String _kitabPlain = '\u0643\u062A\u0627\u0628'; // كتاب

/// পরীক্ষার জন্য ছোট নকল উৎস (এর লেখা আসল কুরআন নয়)।
class _TestSource implements QuranSource {
  @override
  Future<List<Chapter>> chapters() async => const <Chapter>[
        Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 3),
        Chapter(number: 2, nameBn: 'আল-বাকারা', versesCount: 2),
      ];

  @override
  Future<List<Verse>> verses(int chapterNumber) async {
    if (chapterNumber == 1) {
      return const <Verse>[
        Verse(key: '1:1', arabic: '$_ilmWithMarks $_nurWithMarks', translation: 'জ্ঞান আলো'),
        Verse(key: '1:2', arabic: _ahmadWithMarks, translation: 'প্রশংসা ও কৃতজ্ঞতা'),
        Verse(key: '1:3', arabic: _kitabPlain, translation: 'বই পড়ো'),
      ];
    }
    if (chapterNumber == 2) {
      return const <Verse>[
        Verse(key: '2:1', arabic: _ilmPlain, translation: 'জ্ঞান ও আলো একসাথে'),
        Verse(key: '2:2', arabic: _nurPlain, translation: 'বড় আলো'),
      ];
    }
    return <Verse>[];
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('লেখা এক রূপে আনা', () {
    test('আরবি: হরকত বাদ ও আলিফের রূপভেদ এক', () {
      expect(normalizeArabic(_ilmWithMarks), _alIlmPlain);
      expect(normalizeArabic(_ahmadWithMarks), _ahmadPlain);
    });

    test('আরবি: টান (ـ) বাদ', () {
      expect(normalizeArabic('\u0639\u0640\u0644\u0645'), _ilmPlain);
    });

    test('বাংলা: ড়-এর সংযুক্ত ও ভাঙা রূপ এক; অদৃশ্য চিহ্ন বাদ', () {
      expect(
        normalizeBengali('\u09AC\u09DC'),
        normalizeBengali('\u09AC\u09A1\u09BC'),
      );
      expect(normalizeBengali('আ\u200Cলো'), 'আলো');
      expect(normalizeBengali('  আলো   জ্ঞান '), 'আলো জ্ঞান');
    });

    test('বাংলা অঙ্ক ইংরেজিতে', () {
      expect(toAsciiDigits('২:২৫৫'), '2:255');
    });
  });

  group('QuranSearchIndex', () {
    late QuranSearchIndex index;

    setUp(() async {
      index = await QuranSearchIndex.build(_TestSource());
    });

    test('বাংলা: সব শব্দ থাকতে হবে, যেকোনো ক্রমে', () {
      expect(index.search('জ্ঞান আলো').total, 2);
      expect(index.search('আলো জ্ঞান').total, 2);
      expect(index.search('আলো').total, 3);
      expect(index.search('জ্ঞান কৃতজ্ঞতা').total, 0);
    });

    test('আরবি: হরকত ছাড়া লিখলেও হরকতসহ আয়াত মেলে', () {
      expect(index.search(_alIlmPlain).total, 1);
      expect(index.search(_ilmPlain).total, 2);
      expect(index.search(_ahmadPlain).total, 1);
      expect(index.search(_nurPlain).total, 2);
    });

    test('আয়াত-নম্বর ও সূরা-নম্বর', () {
      final SearchResult verse = index.search('২:১');
      expect(verse.total, 1);
      expect(verse.hits.first.verse?.key, '2:1');

      expect(index.search('2:2').hits.first.verse?.key, '2:2');
      expect(index.search('1:99').total, 0);

      final SearchResult chapter = index.search('২');
      expect(chapter.total, 1);
      expect(chapter.hits.first.isChapter, isTrue);
      expect(chapter.hits.first.chapter.number, 2);
      expect(index.search('99').total, 0);
    });

    test('সূরার নাম: হাইফেন ও ফাঁকা নিয়ে ভাবতে হয় না', () {
      for (final String q in <String>['ফাতিহা', 'আলফাতিহা', 'আল ফাতিহা', 'আল-ফাতিহা']) {
        final SearchResult r = index.search(q);
        expect(r.total, 1, reason: q);
        expect(r.hits.first.isChapter, isTrue, reason: q);
        expect(r.hits.first.chapter.number, 1, reason: q);
      }
    });

    test('সীমা: কম দেখায়, কিন্তু মোট সংখ্যা জানায়', () {
      final SearchResult r = index.search('আলো', limit: 2);
      expect(r.hits.length, 2);
      expect(r.total, 3);
      expect(r.truncated, isTrue);
      expect(index.search('আলো').truncated, isFalse);
    });

    test('ফাঁকা লেখায় কিছুই নয়', () {
      expect(index.search('').total, 0);
      expect(index.search('   ').total, 0);
    });
  });

  group('স্ক্রিন (নমুনা তথ্য)', () {
    Future<void> openFromMore(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(AlokpathApp(services: makeServices()));
      await settle(tester);
      await tester.tap(navLabel(AppStrings.tabMore).first);
      await settle(tester);
      await tester.tap(find.text(AppStrings.quranSearch));
      await settle(tester);
    }

    testWidgets('শুরুতে সাহায্যের লেখা দেখায়', (WidgetTester tester) async {
      await openFromMore(tester);

      expect(find.byType(QuranSearchScreen), findsOneWidget);
      expect(find.text(SearchStrings.help), findsOneWidget);
    });

    testWidgets('লিখলে ফল ও মোট সংখ্যা দেখায়', (WidgetTester tester) async {
      await openFromMore(tester);

      await tester.enterText(find.byType(TextField), 'নমুনা অনুবাদ');
      await settle(tester);

      expect(find.text(SearchStrings.resultCount('১১')), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(11));
    });

    testWidgets('ফলে চাপলে রিডার খোলে', (WidgetTester tester) async {
      await openFromMore(tester);

      await tester.enterText(find.byType(TextField), 'নমুনা অনুবাদ');
      await settle(tester);
      await tester.tap(find.byType(ListTile).first);
      await settle(tester);

      expect(find.byType(ReaderScreen), findsOneWidget);
    });

    testWidgets('না মিললে "পাওয়া যায়নি" দেখায়', (WidgetTester tester) async {
      await openFromMore(tester);

      await tester.enterText(find.byType(TextField), 'zzzz');
      await settle(tester);

      expect(find.text(SearchStrings.noResult), findsOneWidget);
    });

    testWidgets('কুরআন ট্যাবের আইকন থেকেও সার্চ খোলে', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(AlokpathApp(services: makeServices()));
      await settle(tester);
      await tester.tap(navLabel(AppStrings.tabQuran).first);
      await settle(tester);
      await tester.tap(find.byTooltip(AppStrings.quranSearch));
      await settle(tester);

      expect(find.byType(QuranSearchScreen), findsOneWidget);
    });
  });
}