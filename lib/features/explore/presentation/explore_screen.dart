import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/explore/data/ayah_topics_data.dart';
import 'package:alokpath/features/explore/data/prophets_data.dart';
import 'package:alokpath/features/explore/data/reading_lists_data.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';
import 'package:alokpath/features/explore/presentation/asma_screen.dart';
import 'package:alokpath/features/explore/presentation/ref_topic_detail_screen.dart';
import 'package:alokpath/features/explore/presentation/ref_topic_list_screen.dart';
import 'package:alokpath/features/explore/presentation/surah_quiz_screen.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// "আরও জানুন": কুইজ, বিষয়ভিত্তিক আয়াত, পাঠের তালিকা, নবীগণ, আল্লাহর ৯৯ নাম ও সম্প্রতি দেখা।
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final AppServices _services;
  List<RefTopic> _recent = const <RefTopic>[];

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final List<String> ids = await _services.recent.load();
    final Map<String, RefTopic> all = <String, RefTopic>{
      for (final RefTopic t in <RefTopic>[
        ...kAyahTopics,
        ...kReadingLists,
        ...kProphets,
      ])
        t.id: t,
    };
    final List<RefTopic> found = <RefTopic>[
      for (final String id in ids)
        if (all.containsKey(id)) all[id]!,
    ];
    if (!mounted) return;
    setState(() => _recent = found);
  }

  /// পাতা খুলে, ফিরে এলে "সম্প্রতি দেখেছেন" নতুন করে পড়ে।
  Future<void> _open(WidgetBuilder builder) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
    await _loadRecent();
  }

  Widget _tile({
    required Key tileKey,
    required IconData icon,
    required String title,
    required String subtitle,
    required WidgetBuilder builder,
  }) {
    return Card(
      child: ListTile(
        key: tileKey,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(builder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(ExploreStrings.title)),
      body: ListView(
        padding: screenPadding(context),
        children: <Widget>[
          Text(ExploreStrings.intro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          _tile(
            tileKey: const Key('explore-quiz'),
            icon: Icons.quiz_outlined,
            title: ExploreStrings.quizTitle,
            subtitle: ExploreStrings.quizSub,
            builder: (BuildContext context) => const SurahQuizScreen(),
          ),
          _tile(
            tileKey: const Key('explore-topics'),
            icon: Icons.category_outlined,
            title: ExploreStrings.topicsTitle,
            subtitle: ExploreStrings.topicsSub,
            builder: (BuildContext context) => const RefTopicListScreen(
              title: ExploreStrings.topicsTitle,
              intro: ExploreStrings.topicsIntro,
              topics: kAyahTopics,
            ),
          ),
          _tile(
            tileKey: const Key('explore-reading'),
            icon: Icons.menu_book_outlined,
            title: ExploreStrings.readingTitle,
            subtitle: ExploreStrings.readingSub,
            builder: (BuildContext context) => RefTopicListScreen(
              title: ExploreStrings.readingTitle,
              intro: ExploreStrings.readingIntro,
              topics: kReadingLists,
            ),
          ),
          _tile(
            tileKey: const Key('explore-prophets'),
            icon: Icons.groups_outlined,
            title: ExploreStrings.prophetsTitle,
            subtitle: ExploreStrings.prophetsSub,
            builder: (BuildContext context) => const RefTopicListScreen(
              title: ExploreStrings.prophetsTitle,
              intro: ExploreStrings.prophetsIntro,
              topics: kProphets,
            ),
          ),
          _tile(
            tileKey: const Key('explore-names'),
            icon: Icons.auto_awesome_outlined,
            title: ExploreStrings.namesTitle,
            subtitle: ExploreStrings.namesSub,
            builder: (BuildContext context) => const AsmaScreen(),
          ),
          if (_recent.isNotEmpty) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Text(
                ExploreStrings.recentTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final RefTopic t in _recent)
              Card(
                child: ListTile(
                  key: Key('recent-${t.id}'),
                  leading: const Icon(Icons.history),
                  title: Text(t.titleBn),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(
                    (BuildContext context) => RefTopicDetailScreen(topic: t),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}