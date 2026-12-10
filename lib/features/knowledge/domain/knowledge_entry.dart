import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/l10n/knowledge_strings.dart';

/// জ্ঞান-কনটেন্টের বিভাগ।
enum KnowledgeCategory { masala, hadith, adhkar, learning }

/// একটি উৎস (বই, প্রকাশনা, ওয়েবসাইট ইত্যাদি)।
class KnowledgeSource {
  const KnowledgeSource({
    required this.title,
    required this.reference,
    this.author,
    this.translator,
    this.publisher,
    this.edition,
    this.url,
    this.licenseNote,
  });

  final String title;

  /// খণ্ড/পৃষ্ঠা/নম্বর, যেখানে পাঠ পাওয়া যাবে।
  final String reference;
  final String? author;
  final String? translator;
  final String? publisher;

  /// সংস্করণ বা সন, যেমন "পুনর্মুদ্রণ-২, অক্টোবর ২০০৯"।
  final String? edition;
  final String? url;

  /// ব্যবহারের অনুমতি বা লাইসেন্স সম্পর্কে নোট (কার কাছ থেকে, কবে, কীভাবে)।
  final String? licenseNote;

  /// ব্যবহারকারীকে দেখানোর স্বীকৃতি-লাইন।
  /// যেমন: "বেহেশতী জেওর, খণ্ড ১ · লেখক: … · অনুবাদ: … · প্রকাশনা: …"
  String get citationBn {
    final List<String> parts = <String>[
      '$title, $reference',
      if (author != null) '${KnowledgeStrings.author}: $author',
      if (translator != null) '${KnowledgeStrings.translator}: $translator',
      if (publisher != null) '${KnowledgeStrings.publisher}: $publisher',
      if (edition != null) '${KnowledgeStrings.edition}: $edition',
    ];
    return parts.join(' · ');
  }
}

/// উৎস ও পর্যালোচনার তথ্যসহ একটি জ্ঞান-এন্ট্রি।
class KnowledgeEntry {
  const KnowledgeEntry({
    required this.id,
    required this.category,
    required this.titleBn,
    required this.bodyBn,
    required this.sources,
    this.reviewStatus = ReviewStatus.notReviewed,
    this.reviewer,
    this.reviewedOn,
    this.arabic,
    this.group,
    this.quranKeys = const <String>[],
  });

  final String id;
  final KnowledgeCategory category;
  final String titleBn;
  final String bodyBn;
  final List<KnowledgeSource> sources;
  final ReviewStatus reviewStatus;

  /// পর্যালোচকের নাম/ভূমিকা (reviewed হলে বাধ্যতামূলক)।
  final String? reviewer;

  /// "YYYY-MM-DD" (reviewed হলে বাধ্যতামূলক)।
  final String? reviewedOn;

  /// আরবি পাঠ (দোয়া ইত্যাদির জন্য; ঐচ্ছিক)।
  final String? arabic;

  /// তালিকায় যে বিভাগের নিচে দেখাবে, যেমন "ঘর" (ঐচ্ছিক)।
  final String? group;

  /// কুরআনের আয়াত হলে "সূরা:আয়াত" নম্বরের তালিকা (যেমন "2:255")।
  /// থাকলে এন্ট্রিতে শোনার বাটন দেখায়। না থাকলে ফাঁকা।
  final List<String> quranKeys;
}