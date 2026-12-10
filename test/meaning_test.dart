import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/audio/domain/meaning_controller.dart';
import 'package:alokpath/features/audio/domain/meaning_speaker.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';

import 'test_helpers.dart';

class _Speaker implements MeaningSpeaker {
  final StreamController<void> _c = StreamController<void>.broadcast();
  final List<String> spoken = <String>[];
  int stops = 0;
  MeaningSpeakResult result = MeaningSpeakResult.started;
  bool voice = true;

  @override
  bool get available => true;

  @override
  Future<bool> hasVoice() async => voice;

  @override
  Stream<void> get finished => _c.stream;

  void finish() => _c.add(null);

  @override
  Future<MeaningSpeakResult> speak(String text) async {
    spoken.add(text);
    return result;
  }

  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  Future<void> dispose() async {
    await _c.close();
  }
}

void main() {
  test('অর্থ পড়া শুরু হয়, আবার চাপলে থামে', () async {
    final _Speaker s = _Speaker();
    final MeaningController c = MeaningController(speaker: s);

    await c.toggle('1:1', 'অনুবাদ এক');
    expect(s.spoken, <String>['অনুবাদ এক']);
    expect(c.currentKey, '1:1');

    await c.toggle('1:1', 'অনুবাদ এক');
    expect(c.currentKey, isNull);
    expect(s.stops, greaterThan(0));
  });

  test('পড়া শেষ হলে অবস্থা খালি হয়', () async {
    final _Speaker s = _Speaker();
    final MeaningController c = MeaningController(speaker: s);

    await c.toggle('1:2', 'অনুবাদ দুই');
    s.finish();
    await pumpEventQueue();
    expect(c.currentKey, isNull);
  });

  test('অন্য আয়াতে চাপলে নতুনটি পড়া হয়', () async {
    final _Speaker s = _Speaker();
    final MeaningController c = MeaningController(speaker: s);

    await c.toggle('1:1', 'এক');
    await c.toggle('1:2', 'দুই');
    expect(s.spoken, <String>['এক', 'দুই']);
    expect(c.currentKey, '1:2');
  });

  test('বাংলা কণ্ঠ না থাকলে বার্তা আসে ও অবস্থা খালি হয়', () async {
    final _Speaker s = _Speaker()..result = MeaningSpeakResult.noVoice;
    final MeaningController c = MeaningController(speaker: s);
    final int before = c.errorSerial;

    await c.toggle('1:1', 'অনুবাদ');
    expect(c.currentKey, isNull);
    expect(c.errorText, isNotNull);
    expect(c.errorSerial, before + 1);
  });

  test('খালি লেখা বা ব্যবস্থা না থাকলে কিছু হয় না', () async {
    final _Speaker s = _Speaker();
    final MeaningController c = MeaningController(speaker: s);
    await c.toggle('1:1', '   ');
    expect(s.spoken, isEmpty);

    final MeaningController none =
        MeaningController(speaker: const NoMeaningSpeaker());
    await none.toggle('1:1', 'অনুবাদ');
    expect(none.currentKey, isNull);
    expect(none.available, isFalse);
  });

  test('সুইচ ডিফল্টে বন্ধ; চালালে মনে থাকে; কণ্ঠ না থাকলে দেখানো হয় না', () async {
    final MemoryMeaningPrefsStore prefs = MemoryMeaningPrefsStore();
    final _Speaker s = _Speaker();
    final MeaningController c = MeaningController(speaker: s, prefs: prefs);

    expect(c.enabled, isFalse);
    expect(c.visible, isFalse);

    await c.setEnabled(true);
    expect(c.visible, isTrue);

    final MeaningController again = MeaningController(speaker: s, prefs: prefs);
    await again.load();
    expect(again.enabled, isTrue);
    expect(again.visible, isTrue);

    final _Speaker noVoice = _Speaker()..voice = false;
    final MeaningController d = MeaningController(speaker: noVoice);
    await d.setEnabled(true);
    expect(d.voiceOk, isFalse);
    expect(d.visible, isFalse);
  });

  Future<void> pumpReader(WidgetTester tester, AppServices services) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: const ReaderScreen(
          chapter: Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
        ),
      ),
    );
    await settle(tester);
  }

  AppServices servicesWith(MeaningController m) => AppServices(
        quranSource: const SampleQuranSource(),
        bookmarks: InMemoryBookmarks(),
        progress: InMemoryProgress(),
        meaning: m,
      );

  testWidgets('সুইচ চালু ও কণ্ঠ থাকলে অর্থ-বোতাম চাপলে ওই আয়াতের অনুবাদ পড়া হয়',
      (WidgetTester tester) async {
    final _Speaker s = _Speaker();
    final MeaningController m = MeaningController(speaker: s);
    await m.setEnabled(true);
    final List<Verse> verses = await const SampleQuranSource().verses(1);

    await pumpReader(tester, servicesWith(m));
    await tester.tap(find.byKey(const Key('verse-meaning-1:1')));
    await settle(tester);

    expect(s.spoken, <String>[verses.first.translation]);
  });

  testWidgets('সুইচ বন্ধ থাকলে (ডিফল্ট) অর্থ-বোতাম দেখা যায় না',
      (WidgetTester tester) async {
    await pumpReader(tester, servicesWith(MeaningController(speaker: _Speaker())));
    expect(find.byKey(const Key('verse-meaning-1:1')), findsNothing);
  });

  testWidgets('বাংলা কণ্ঠ না থাকলে সুইচ চালু থাকলেও বোতাম দেখা যায় না',
      (WidgetTester tester) async {
    final MeaningController m = MeaningController(speaker: _Speaker()..voice = false);
    await m.setEnabled(true);
    await pumpReader(tester, servicesWith(m));
    expect(find.byKey(const Key('verse-meaning-1:1')), findsNothing);
  });

  testWidgets('অর্থ পড়ার ব্যবস্থা না থাকলে বোতাম দেখা যায় না',
      (WidgetTester tester) async {
    await pumpReader(tester, makeServices());
    expect(find.byKey(const Key('verse-meaning-1:1')), findsNothing);
  });
}