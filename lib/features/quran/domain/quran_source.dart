import 'package:alokpath/features/quran/domain/quran_models.dart';

/// কুরআনের তথ্য কোথা থেকে আসে তার চুক্তি।
/// এখন নমুনা-উৎস। পরে সিঙ্ক-করা ডাটাবেস থেকে পড়া উৎস বসবে।
abstract class QuranSource {
  Future<List<Chapter>> chapters();

  /// সূরা নম্বর দিলে তার সব আয়াত (ক্রমানুসারে)। অজানা সূরায় খালি তালিকা।
  Future<List<Verse>> verses(int chapterNumber);
}