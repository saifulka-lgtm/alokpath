import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/verse_key.dart';
import 'package:alokpath/features/quran/data/sample_quran_source.dart';
import 'package:alokpath/features/quran/domain/quran_stores.dart';

/// টেস্টের জন্য মেমরিতে রাখা নকল বুকমার্ক (আসল ডাটাবেস লাগে না)।
class InMemoryBookmarks implements BookmarkStore {
  final List<String> _items = <String>[];

  @override
  Future<bool> toggle(String verseKey) async {
    checkVerseKey(verseKey);
    if (_items.contains(verseKey)) {
      _items.remove(verseKey);
      return false;
    }
    _items.insert(0, verseKey);
    return true;
  }

  @override
  Future<bool> isBookmarked(String verseKey) async => _items.contains(verseKey);

  @override
  Future<List<String>> all() async => List<String>.of(_items);
}

class InMemoryProgress implements ReadingProgressStore {
  String? _key;

  @override
  Future<void> save(String verseKey) async {
    checkVerseKey(verseKey);
    _key = verseKey;
  }

  @override
  Future<String?> load() async => _key;
}

AppServices makeServices() {
  return AppServices(
    quranSource: const SampleQuranSource(),
    bookmarks: InMemoryBookmarks(),
    progress: InMemoryProgress(),
  );
}

/// নিচের ট্যাব-বারের ভেতরের লেখা খোঁজে।
Finder navLabel(String text) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(text),
  );
}

/// স্ক্রিন বদল ও async কাজ শেষ হওয়ার জন্য কয়েকবার pump করে।
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}