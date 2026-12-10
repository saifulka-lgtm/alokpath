import 'dart:convert';

import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';

enum ReviewVerdict { ok, fix }

/// একটি এন্ট্রি নিয়ে পর্যালোচকের মতামত।
class ReviewNote {
  const ReviewNote({required this.verdict, this.text = ''});

  final ReviewVerdict verdict;
  final String text;
}

/// মতামত ফোনে জমা রাখার চুক্তি।
abstract class ReviewNoteStore {
  Future<Map<String, ReviewNote>> loadAll();

  /// [note] null হলে ওই এন্ট্রির মতামত মুছে যায়।
  Future<void> save(String entryId, ReviewNote? note);
}

class InMemoryReviewNoteStore implements ReviewNoteStore {
  final Map<String, ReviewNote> _items = <String, ReviewNote>{};

  @override
  Future<Map<String, ReviewNote>> loadAll() async =>
      Map<String, ReviewNote>.of(_items);

  @override
  Future<void> save(String entryId, ReviewNote? note) async {
    if (note == null) {
      _items.remove(entryId);
    } else {
      _items[entryId] = note;
    }
  }
}

String encodeReviewNotes(Map<String, ReviewNote> notes) {
  final Map<String, Object?> out = <String, Object?>{
    for (final MapEntry<String, ReviewNote> e in notes.entries)
      e.key: <String, Object?>{
        'v': e.value.verdict == ReviewVerdict.ok ? 'ok' : 'fix',
        't': e.value.text,
      },
  };
  return jsonEncode(out);
}

Map<String, ReviewNote> decodeReviewNotes(String? text) {
  if (text == null || text.isEmpty) return <String, ReviewNote>{};
  try {
    final Object? decoded = jsonDecode(text);
    if (decoded is! Map) return <String, ReviewNote>{};
    final Map<String, ReviewNote> out = <String, ReviewNote>{};
    for (final MapEntry<Object?, Object?> e in decoded.entries) {
      final Object? v = e.value;
      if (e.key is String && v is Map) {
        final String verdict = '${v['v']}';
        out[e.key as String] = ReviewNote(
          verdict: verdict == 'ok' ? ReviewVerdict.ok : ReviewVerdict.fix,
          text: '${v['t'] ?? ''}',
        );
      }
    }
    return out;
  } catch (_) {
    return <String, ReviewNote>{};
  }
}

/// হোয়াটসঅ্যাপে পাঠানোর রিপোর্ট: গণনা, সংশোধনের তালিকা, ঠিক-থাকা আইডি
/// এবং পুরো অ্যাপ নিয়ে লেখা সাধারণ মতামত ("general-" দিয়ে শুরু আইডি)।
String buildReviewReport(
  List<KnowledgeEntry> entries,
  Map<String, ReviewNote> notes, {
  required String date,
}) {
  final List<String> okIds = <String>[];
  final List<String> fixLines = <String>[];
  int pending = 0;
  for (final KnowledgeEntry e in entries) {
    final ReviewNote? n = notes[e.id];
    if (n == null) {
      pending++;
    } else if (n.verdict == ReviewVerdict.ok) {
      okIds.add(e.id);
    } else {
      final String t = n.text.trim();
      fixLines.add('- ${e.id} (${e.titleBn})${t.isEmpty ? '' : ': $t'}');
    }
  }

  final List<String> generalKeys = notes.keys
      .where((String k) => k.startsWith('general-'))
      .toList()
    ..sort();
  final List<String> generalLines = <String>[
    for (final String k in generalKeys)
      if (notes[k]!.text.trim().isNotEmpty) '- ${notes[k]!.text.trim()}',
  ];

  final StringBuffer b = StringBuffer()
    ..writeln('আলোকপথ — দোয়া যাচাই রিপোর্ট')
    ..writeln('তারিখ: $date')
    ..writeln(
      'মোট ${entries.length}টি | ঠিক আছে ${okIds.length}টি | '
      'সংশোধন ${fixLines.length}টি | এখনো দেখা হয়নি $pendingটি',
    );
  if (fixLines.isNotEmpty) {
    b
      ..writeln()
      ..writeln('সংশোধন দরকার:')
      ..writeln(fixLines.join('\n'));
  }
  if (generalLines.isNotEmpty) {
    b
      ..writeln()
      ..writeln('পুরো অ্যাপ নিয়ে মতামত:')
      ..writeln(generalLines.join('\n'));
  }
  if (okIds.isNotEmpty) {
    b
      ..writeln()
      ..writeln('ঠিক আছে: ${okIds.join(', ')}');
  }
  return b.toString().trimRight();
}