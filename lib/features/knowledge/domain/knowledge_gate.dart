import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';

/// বিভাগটি অ্যাপে চালু কি না (FeatureFlags অনুযায়ী)।
/// প্রিভিউ-মোডে (শুধু ডেভেলপারের ফোন) দোয়া বিভাগ দেখা যায়।
bool isCategoryEnabled(KnowledgeCategory category) {
  switch (category) {
    case KnowledgeCategory.masala:
      return FeatureFlags.masala;
    case KnowledgeCategory.hadith:
      return FeatureFlags.hadith;
    case KnowledgeCategory.learning:
      return FeatureFlags.learning;
    case KnowledgeCategory.adhkar:
      return FeatureFlags.adhkar || FeatureFlags.reviewPreview;
  }
}

/// ব্যবহারকারীকে দেখানো যাবে শুধু সেই এন্ট্রি, যা পর্যালোচিত এবং
/// যার বিভাগ চালু। অপর্যালোচিত এন্ট্রি কখনো দেখানো হয় না —
/// শুধু ALOKPATH_PREVIEW দিয়ে চালানো ডেভেলপার-প্রিভিউ ছাড়া।
List<KnowledgeEntry> visibleEntries(
  List<KnowledgeEntry> all, {
  bool Function(KnowledgeCategory)? isEnabled,
}) {
  final bool Function(KnowledgeCategory) enabled = isEnabled ?? isCategoryEnabled;
  return all
      .where((KnowledgeEntry e) =>
          (e.reviewStatus == ReviewStatus.reviewed || FeatureFlags.reviewPreview) &&
          enabled(e.category))
      .toList();
}