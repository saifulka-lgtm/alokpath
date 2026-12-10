import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/path/data/shared_prefs_path_stores.dart';
import 'package:alokpath/features/path/domain/path_models.dart';
import 'package:alokpath/features/path/presentation/journal_screen.dart';
import 'package:alokpath/features/path/presentation/path_screen.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/l10n/path_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  final DateTime fixedNow = DateTime(2026, 10, 31);

  AppServices servicesWith(HabitStore habits, JournalStore journal) {
    return AppServices(
      quranSource: const SampleQuranSource(),
      bookmarks: InMemoryBookmarks(),
      progress: InMemoryProgress(),
      habits: habits,
      journal: journal,
    );
  }

  Future<void> pump(WidgetTester tester, AppServices s, Widget home) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: s, child: child!),
        home: home,
      ),
    );
    await settle(tester);
  }

  String textOf(WidgetTester tester, String key) {
    return tester.widget<Text>(find.byKey(Key(key))).data!;
  }

  test('sanitizeHabits: ফাঁকা বাদ, একই নাম একবার, সর্বোচ্চ তিনটি', () {
    expect(
      sanitizeHabits(<String>['', '  ক  ', 'ক', 'খ', 'গ', 'ঘ']),
      <String>['ক', 'খ', 'গ'],
    );
    final String long = 'অ' * 60;
    expect(sanitizeHabits(<String>[long]).single.length, maxHabitLen);
  });

  test('weekIndex: সপ্তাহ গোনা', () {
    expect(weekIndex(DateTime(2024, 1, 1)), 0);
    expect(weekIndex(DateTime(2024, 1, 7)), 0);
    expect(weekIndex(DateTime(2024, 1, 8)), 1);
    expect(weekIndex(DateTime(2020, 1, 1)), 0);
  });

  test('JournalEntry.fromJson: ভুল বাদ, ঠিক থাকে', () {
    expect(JournalEntry.fromJson('x'), isNull);
    expect(
      JournalEntry.fromJson(<String, Object>{'id': 'a', 'dateKey': 'bad', 'text': 'x'}),
      isNull,
    );
    expect(
      JournalEntry.fromJson(<String, Object>{'id': 'a', 'dateKey': '2026-10-31', 'text': '  '}),
      isNull,
    );
    final JournalEntry? ok = JournalEntry.fromJson(
      <String, Object>{'id': 'a', 'dateKey': '2026-10-31', 'text': 'ঠিক'},
    );
    expect(ok!.text, 'ঠিক');
  });

  test('মেমরি অভ্যাস: দিন অনুযায়ী আলাদা টিক', () async {
    final MemoryHabitStore store = MemoryHabitStore();
    await store.saveHabits(<String>['ক', 'খ']);
    expect(await store.loadHabits(), <String>['ক', 'খ']);
    expect(await store.toggle('2026-10-31', 'ক'), isTrue);
    expect(await store.doneOn('2026-10-31'), <String>{'ক'});
    expect(await store.doneOn('2026-10-30'), isEmpty);
    expect(await store.toggle('2026-10-31', 'ক'), isFalse);
    expect(await store.doneOn('2026-10-31'), isEmpty);
  });

  test('SharedPrefs অভ্যাস: রাখা, ফেরত পাওয়া, ভুল পরিষ্কার', () async {
    final SharedPrefsHabitStore store = SharedPrefsHabitStore();
    await store.saveHabits(<String>['ক', 'খ']);
    expect(await store.loadHabits(), <String>['ক', 'খ']);
    expect(await store.toggle('2026-10-31', 'খ'), isTrue);
    expect(await store.doneOn('2026-10-31'), <String>{'খ'});

    SharedPreferences.setMockInitialValues(<String, Object>{
      'path_habits': <String>['', 'ক', 'ক', 'খ', 'গ', 'ঘ'],
    });
    expect(await SharedPrefsHabitStore().loadHabits(), <String>['ক', 'খ', 'গ']);
  });

  test('মেমরি খাতা: নতুন আগে, মোছা যায়, সর্বোচ্চ ৫০০', () async {
    final MemoryJournalStore store = MemoryJournalStore();
    await store.add(const JournalEntry(id: '1', dateKey: '2026-10-30', text: 'পুরোনো'));
    await store.add(const JournalEntry(id: '2', dateKey: '2026-10-31', text: 'নতুন'));
    expect((await store.all()).map((JournalEntry e) => e.id), <String>['2', '1']);
    await store.remove('2');
    expect((await store.all()).single.id, '1');

    final MemoryJournalStore big = MemoryJournalStore();
    for (int i = 0; i < maxJournalEntries + 5; i++) {
      await big.add(JournalEntry(id: '$i', dateKey: '2026-10-31', text: 'লেখা'));
    }
    final List<JournalEntry> all = await big.all();
    expect(all.length, maxJournalEntries);
    expect(all.first.id, '${maxJournalEntries + 4}');
  });

  test('SharedPrefs খাতা: রাখা, মোছা, ভুল লেখা বাদ', () async {
    final SharedPrefsJournalStore store = SharedPrefsJournalStore();
    await store.add(const JournalEntry(id: 'a', dateKey: '2026-10-30', text: 'এক'));
    await store.add(const JournalEntry(id: 'b', dateKey: '2026-10-31', text: 'দুই'));
    expect((await store.all()).map((JournalEntry e) => e.id), <String>['b', 'a']);
    await store.remove('b');
    expect((await store.all()).single.id, 'a');

    SharedPreferences.setMockInitialValues(<String, Object>{
      'path_journal': <String>[
        'json নয়',
        '{"id":"a","dateKey":"2026-10-31","text":"ঠিক"}',
        '{"id":"b","dateKey":"bad","text":"x"}',
      ],
    });
    final List<JournalEntry> loaded = await SharedPrefsJournalStore().all();
    expect(loaded.length, 1);
    expect(loaded.single.text, 'ঠিক');
  });

  testWidgets('অভ্যাস না থাকলে বাছাইয়ের পর্দা; সর্বোচ্চ তিনটি; সংরক্ষণের পর টিক-তালিকা',
      (WidgetTester tester) async {
    final MemoryHabitStore habits = MemoryHabitStore();
    await pump(
      tester,
      servicesWith(habits, MemoryJournalStore()),
      PathScreen(now: () => fixedNow),
    );

    expect(find.byKey(const Key('path-preset-0')), findsOneWidget);
  
    await tester.tap(find.byKey(const Key('path-preset-0')));
    await tester.tap(find.byKey(const Key('path-preset-1')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('path-custom')), 'আমার অভ্যাস');
    await tester.tap(find.byKey(const Key('path-add-custom')));
    await settle(tester);
    expect(textOf(tester, 'path-selected-count'), 'বেছেছেন: ৩/৩');

    // চতুর্থটি বাছা যায় না।
    await tester.tap(find.byKey(const Key('path-preset-2')));
    await settle(tester);
    expect(
      tester.widget<FilterChip>(find.byKey(const Key('path-preset-2'))).selected,
      isFalse,
    );
    expect(textOf(tester, 'path-selected-count'), 'বেছেছেন: ৩/৩');

    await tester.tap(find.byKey(const Key('path-save')));
    await settle(tester);
    expect(
      await habits.loadHabits(),
      <String>[PathStrings.presets[0], PathStrings.presets[1], 'আমার অভ্যাস'],
    );
    expect(find.byKey(const Key('path-habit-0')), findsOneWidget);
    expect(textOf(tester, 'path-progress'), 'আজ: ০/৩');

    await tester.tap(find.byKey(const Key('path-habit-0')));
    await settle(tester);
    expect(textOf(tester, 'path-progress'), 'আজ: ১/৩');
    expect(await habits.doneOn('2026-10-31'), <String>{PathStrings.presets[0]});
  });

  testWidgets('আগের অভ্যাস থাকলে টিক-তালিকা; খতম ও সাপ্তাহিক প্রশ্ন দেখায়',
      (WidgetTester tester) async {
    final MemoryHabitStore habits = MemoryHabitStore();
    await habits.saveHabits(<String>['ক', 'খ']);
    await pump(
      tester,
      servicesWith(habits, MemoryJournalStore()),
      PathScreen(now: () => fixedNow),
    );

    expect(find.byKey(const Key('path-habit-0')), findsOneWidget);
    expect(find.byKey(const Key('path-habit-1')), findsOneWidget);
    expect(find.byKey(const Key('path-habit-2')), findsNothing);
    expect(find.byKey(const Key('path-khatam')), findsNothing);
    expect(
      textOf(tester, 'path-prompt'),
      PathStrings.prompts[weekIndex(fixedNow) % PathStrings.prompts.length],
    );

    await tester.tap(find.byKey(const Key('path-edit')));
    await settle(tester);
    expect(textOf(tester, 'path-selected-count'), 'বেছেছেন: ২/৩');
    await tester.tap(find.byKey(const Key('path-cancel-edit')));
    await settle(tester);
    expect(find.byKey(const Key('path-habit-0')), findsOneWidget);
  });

  testWidgets('সাপ্তাহিক প্রশ্নে "এই নিয়ে লিখুন" চাপলে খাতা খোলে ও লেখা রাখা যায়',
      (WidgetTester tester) async {
    final MemoryHabitStore habits = MemoryHabitStore();
    await habits.saveHabits(<String>['ক']);
    final MemoryJournalStore journal = MemoryJournalStore();
    await pump(
      tester,
      servicesWith(habits, journal),
      PathScreen(now: () => fixedNow),
    );

    await tester.tap(find.byKey(const Key('path-write')));
    await settle(tester);
    expect(find.byKey(const Key('journal-prompt')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('journal-input')), 'আজ ভালো লেগেছে');
    await tester.tap(find.byKey(const Key('journal-save')));
    await settle(tester);

    final List<JournalEntry> all = await journal.all();
    expect(all.length, 1);
    expect(all.single.text, 'আজ ভালো লেগেছে');
    expect(all.single.dateKey, '2026-10-31');
  });

  testWidgets('ভাবনার খাতা: খালি লেখা রাখা যায় না; লেখা দেখায় ও মোছা যায়',
      (WidgetTester tester) async {
    final MemoryJournalStore journal = MemoryJournalStore();
    await pump(
      tester,
      servicesWith(MemoryHabitStore(), journal),
      JournalScreen(now: () => fixedNow),
    );

    expect(find.text(PathStrings.journalEmpty), findsOneWidget);
    await tester.tap(find.byKey(const Key('journal-save')));
    await settle(tester);
    expect(await journal.all(), isEmpty);

    await tester.enterText(find.byKey(const Key('journal-input')), 'শুকরিয়া');
    await tester.tap(find.byKey(const Key('journal-save')));
    await settle(tester);
    expect(find.text('শুকরিয়া'), findsOneWidget);
    expect((await journal.all()).length, 1);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await settle(tester);
    expect(find.text('শুকরিয়া'), findsNothing);
    expect(await journal.all(), isEmpty);
  });
}