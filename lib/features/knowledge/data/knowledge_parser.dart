import 'dart:convert';

import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';

final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final RegExp _keyPattern = RegExp(r'^\d{1,3}:\d{1,3}$');

/// JSON লেখা থেকে এন্ট্রির তালিকা বানায়। নিয়ম না মানলে FormatException।
/// "_" দিয়ে শুরু হওয়া কী (যেমন "_নির্দেশ") উপেক্ষা করা হয়।
List<KnowledgeEntry> parseKnowledgeEntries(String jsonText) {
  final Object? decoded;
  try {
    decoded = jsonDecode(jsonText);
  } on FormatException catch (e) {
    throw FormatException('JSON পড়া যায়নি: ${e.message}');
  }
  if (decoded is! List) {
    throw const FormatException('সবার ওপরে এন্ট্রির তালিকা (JSON array) থাকতে হবে');
  }

  final List<KnowledgeEntry> result = <KnowledgeEntry>[];
  final Set<String> ids = <String>{};

  for (int i = 0; i < decoded.length; i++) {
    final Object? raw = decoded[i];
    final String where = 'এন্ট্রি ${i + 1}';
    if (raw is! Map) {
      throw FormatException('$where: অবজেক্ট হতে হবে');
    }
    final Map<String, Object?> map = <String, Object?>{
      for (final MapEntry<Object?, Object?> e in raw.entries)
        if (e.key is String && !(e.key as String).startsWith('_'))
          e.key as String: e.value,
    };

    final String id = _requiredString(map, 'id', where);
    if (!ids.add(id)) {
      throw FormatException('$where: id "$id" আগেই ব্যবহার হয়েছে');
    }

    final String categoryName = _requiredString(map, 'category', where);
    KnowledgeCategory? category;
    for (final KnowledgeCategory c in KnowledgeCategory.values) {
      if (c.name == categoryName) category = c;
    }
    if (category == null) {
      throw FormatException('$where: অজানা category "$categoryName"');
    }

    final String title = _requiredString(map, 'title', where);
    final String body = _requiredString(map, 'body', where);
    final String? arabic = _optionalString(map, 'arabic');
    final String? group = _optionalString(map, 'group');
        final List<String> quranKeys = <String>[];
    final Object? rawKeys = map['quranKeys'];
    if (rawKeys != null) {
      if (rawKeys is! List) {
        throw FormatException('$where: "quranKeys" তালিকা হতে হবে');
      }
      for (final Object? k in rawKeys) {
        if (k is! String || !_keyPattern.hasMatch(k)) {
          throw FormatException('$where: quranKeys-এ "সূরা:আয়াত" ধরনের নম্বর লাগবে, পাওয়া গেছে "$k"');
        }
        quranKeys.add(k);
      }
    }
    final Object? rawSources = map['sources'];
    if (rawSources is! List || rawSources.isEmpty) {
      throw FormatException('$where: কমপক্ষে একটি উৎস (sources) লাগবে');
    }
    final List<KnowledgeSource> sources = <KnowledgeSource>[];
    for (int s = 0; s < rawSources.length; s++) {
      final Object? rs = rawSources[s];
      final String sWhere = '$where, উৎস ${s + 1}';
      if (rs is! Map) {
        throw FormatException('$sWhere: অবজেক্ট হতে হবে');
      }
      final Map<String, Object?> sm = <String, Object?>{
        for (final MapEntry<Object?, Object?> e in rs.entries)
          if (e.key is String) e.key as String: e.value,
      };
      sources.add(
        KnowledgeSource(
          title: _requiredString(sm, 'title', sWhere),
          reference: _requiredString(sm, 'reference', sWhere),
          author: _optionalString(sm, 'author'),
          translator: _optionalString(sm, 'translator'),
          publisher: _optionalString(sm, 'publisher'),
          edition: _optionalString(sm, 'edition'),
          url: _optionalString(sm, 'url'),
          licenseNote: _optionalString(sm, 'licenseNote'),
        ),
      );
    }

    final String statusName = _optionalString(map, 'reviewStatus') ?? 'notReviewed';
    ReviewStatus status;
    String? reviewer;
    String? reviewedOn;
    if (statusName == 'notReviewed') {
      status = ReviewStatus.notReviewed;
    } else if (statusName == 'reviewed') {
      status = ReviewStatus.reviewed;
      reviewer = _optionalString(map, 'reviewer');
      reviewedOn = _optionalString(map, 'reviewedOn');
      if (reviewer == null) {
        throw FormatException('$where: "reviewed" হলে reviewer (পর্যালোচকের নাম) লাগবে');
      }
      if (reviewedOn == null || !_datePattern.hasMatch(reviewedOn)) {
        throw FormatException('$where: "reviewed" হলে reviewedOn (YYYY-MM-DD) লাগবে');
      }
      if (sources.any((KnowledgeSource s) => s.licenseNote == null)) {
        throw FormatException(
          '$where: "reviewed" হলে প্রতিটি উৎসে licenseNote (ব্যবহারের অনুমতির সূত্র) লাগবে',
        );
      }
    } else {
      throw FormatException('$where: অজানা reviewStatus "$statusName"');
    }

    result.add(
      KnowledgeEntry(
        id: id,
        category: category,
        titleBn: title,
        bodyBn: body,
        arabic: arabic,
        group: group,
        quranKeys: quranKeys,
        sources: sources,
        reviewStatus: status,
        reviewer: reviewer,
        reviewedOn: reviewedOn,
      ),
    );
  }
  return result;
}

String _requiredString(Map<String, Object?> map, String key, String where) {
  final Object? value = map[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$where: "$key" লাগবে ও ফাঁকা হওয়া যাবে না');
  }
  return value.trim();
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}