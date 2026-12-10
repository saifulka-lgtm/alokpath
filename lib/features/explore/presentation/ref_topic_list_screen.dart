import 'package:flutter/material.dart';

import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/explore/domain/ref_topic.dart';
import 'package:alokpath/features/explore/presentation/ref_topic_detail_screen.dart';
import 'package:alokpath/l10n/explore_strings.dart';

/// বিষয় বা নবীদের তালিকা; একটিতে চাপলে তার আয়াতগুলো খোলে।
class RefTopicListScreen extends StatelessWidget {
  const RefTopicListScreen({
    super.key,
    required this.title,
    required this.intro,
    required this.topics,
  });

  final String title;
  final String intro;
  final List<RefTopic> topics;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: screenPadding(context),
        children: <Widget>[
          Text(intro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                ExploreStrings.pendingBanner,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
          for (final RefTopic t in topics)
            Card(
              child: ListTile(
                key: Key('topic-${t.id}'),
                title: Text(t.titleBn),
                subtitle: Text(ExploreStrings.countLabel(t.verseKeys.length)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          RefTopicDetailScreen(topic: t),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}