import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:alokpath/features/knowledge/data/knowledge_parser.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_repository.dart';

/// assets/knowledge/entries.json থেকে এন্ট্রি পড়ে।
/// ফাইল না থাকলে বা ভুল হলে খালি তালিকা ফেরায়; অ্যাপ ভাঙে না।
class AssetKnowledgeRepository implements KnowledgeRepository {
  AssetKnowledgeRepository({
    Future<String> Function(String path)? loader,
    this.path = 'assets/knowledge/entries.json',
  }) : _loader = loader ?? ((String p) => rootBundle.loadString(p));

  final Future<String> Function(String path) _loader;
  final String path;

  @override
  Future<List<KnowledgeEntry>> load() async {
    try {
      final String text = await _loader(path);
      return parseKnowledgeEntries(text);
    } catch (e) {
      debugPrint('জ্ঞান-ডেটা পড়া যায়নি: $e');
      return <KnowledgeEntry>[];
    }
  }
}