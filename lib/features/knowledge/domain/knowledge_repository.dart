import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';

/// জ্ঞান-এন্ট্রির উৎস। আসল অ্যাপে অ্যাসেট-ফাইল, টেস্টে মেমরি।
abstract class KnowledgeRepository {
  Future<List<KnowledgeEntry>> load();
}

/// কিছু নেই এমন উৎস (ডিফল্ট)।
class EmptyKnowledgeRepository implements KnowledgeRepository {
  const EmptyKnowledgeRepository();

  @override
  Future<List<KnowledgeEntry>> load() async => <KnowledgeEntry>[];
}

/// মেমরিতে রাখা এন্ট্রি (টেস্টের জন্য)।
class MemoryKnowledgeRepository implements KnowledgeRepository {
  MemoryKnowledgeRepository(this.entries);

  final List<KnowledgeEntry> entries;

  @override
  Future<List<KnowledgeEntry>> load() async => List<KnowledgeEntry>.of(entries);
}