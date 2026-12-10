import 'package:flutter/material.dart';

import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/core/placeholder_screen.dart';
import 'package:alokpath/features/about/presentation/about_screen.dart';
import 'package:alokpath/features/backup/presentation/backup_screen.dart';
import 'package:alokpath/features/explore/presentation/explore_screen.dart';
import 'package:alokpath/features/fast_log/presentation/fast_log_screen.dart';
import 'package:alokpath/features/hijri/presentation/hijri_screen.dart';
import 'package:alokpath/features/islamic_days/presentation/islamic_days_screen.dart';
import 'package:alokpath/features/khatam/presentation/khatam_screen.dart';
import 'package:alokpath/features/knowledge/domain/knowledge_entry.dart';
import 'package:alokpath/features/knowledge/presentation/knowledge_list_screen.dart';
import 'package:alokpath/features/learn/presentation/learn_home_screen.dart';
import 'package:alokpath/features/path/presentation/path_screen.dart';
import 'package:alokpath/features/prayer_log/presentation/prayer_log_screen.dart';
import 'package:alokpath/features/ramadan/presentation/ramadan_screen.dart';
import 'package:alokpath/features/search/presentation/quran_search_screen.dart';
import 'package:alokpath/features/settings/presentation/settings_screen.dart';
import 'package:alokpath/features/tasbih/presentation/tasbih_screen.dart';
import 'package:alokpath/features/zakat/presentation/zakat_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/backup_strings.dart';
import 'package:alokpath/l10n/explore_strings.dart';
import 'package:alokpath/l10n/fast_log_strings.dart';
import 'package:alokpath/l10n/knowledge_screen_strings.dart';
import 'package:alokpath/l10n/islam_learn_strings.dart';
import 'package:alokpath/l10n/islamic_days_strings.dart';
import 'package:alokpath/l10n/khatam_strings.dart';
import 'package:alokpath/l10n/learn_strings.dart';
import 'package:alokpath/l10n/path_strings.dart';
import 'package:alokpath/l10n/prayer_log_strings.dart';
import 'package:alokpath/l10n/tasbih_strings.dart';

class _MoreItem {
  _MoreItem(this.title, this.icon, {this.builder});

  final String title;
  final IconData icon;

  /// দেওয়া না থাকলে "এখনো তৈরি হয়নি" স্ক্রিন খোলে।
  final WidgetBuilder? builder;
}

/// "আরও" ট্যাব: বাকি সব ফিচারের তালিকা।
/// বন্ধ থাকা ফিচার (হাদিস, মাসআলা, যাকাত, ইসলাম শিখুন) তালিকায় আসে না।
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_MoreItem> items = <_MoreItem>[
      _MoreItem(
        AppStrings.hijri,
        Icons.calendar_month,
        builder: (BuildContext context) => const HijriScreen(),
      ),
      _MoreItem(
        AppStrings.ramadan,
        Icons.nightlight_round,
        builder: (BuildContext context) => const RamadanScreen(),
      ),
      _MoreItem(
        TasbihStrings.title,
        Icons.touch_app_outlined,
        builder: (BuildContext context) => const TasbihScreen(),
      ),
      _MoreItem(
        PrayerLogStrings.title,
        Icons.checklist,
        builder: (BuildContext context) => const PrayerLogScreen(),
      ),
      _MoreItem(
        AppStrings.quranSearch,
        Icons.search,
        builder: (BuildContext context) => const QuranSearchScreen(),
      ),
      _MoreItem(
        LearnStrings.title,
        Icons.school_outlined,
        builder: (BuildContext context) => const LearnHomeScreen(),
      ),
      if (FeatureFlags.learning)
        _MoreItem(
          IslamLearnStrings.title,
          Icons.auto_stories_outlined,
          builder: (BuildContext context) => const KnowledgeListScreen(
            category: KnowledgeCategory.learning,
            title: IslamLearnStrings.title,
          ),
        ),
      _MoreItem(AppStrings.tafsir, Icons.auto_stories),
      if (FeatureFlags.hadith)
        _MoreItem(
          AppStrings.hadith,
          Icons.menu_book,
          builder: (BuildContext context) => const KnowledgeListScreen(
            category: KnowledgeCategory.hadith,
            title: AppStrings.hadith,
          ),
        ),
      if (FeatureFlags.masala)
        _MoreItem(
          AppStrings.masala,
          Icons.gavel,
          builder: (BuildContext context) => const KnowledgeListScreen(
            category: KnowledgeCategory.masala,
            title: AppStrings.masala,
          ),
        ),
      if (FeatureFlags.zakat)
        _MoreItem(
          AppStrings.zakat,
          Icons.calculate,
          builder: (BuildContext context) => const ZakatScreen(),
        ),
      _MoreItem(
        AppStrings.settings,
        Icons.settings,
        builder: (BuildContext context) => const SettingsScreen(),
      ),
      _MoreItem(
        ExploreStrings.title,
        Icons.lightbulb_outline,
        builder: (BuildContext context) => const ExploreScreen(),
      ),
      _MoreItem(
        PathStrings.title,
        Icons.explore_outlined,
        builder: (BuildContext context) => const PathScreen(),
      ),
      _MoreItem(
        FastLogStrings.title,
        Icons.event_available,
        builder: (BuildContext context) => const FastLogScreen(),
      ),
      _MoreItem(
        KhatamStrings.title,
        Icons.menu_book_outlined,
        builder: (BuildContext context) => const KhatamScreen(),
      ),
      _MoreItem(
        IslamicDaysStrings.title,
        Icons.event_note,
        builder: (BuildContext context) => const IslamicDaysScreen(),
      ),
      _MoreItem(
        BackupStrings.title,
        Icons.backup_outlined,
        builder: (BuildContext context) => const BackupScreen(),
      ),
      _MoreItem(
        AppStrings.about,
        Icons.info_outline,
        builder: (BuildContext context) => const AboutScreen(),
      ),
      // দোয়া তালিকার শেষে: আগের আইটেমের জায়গা যেন না সরে (টেস্ট ও অভ্যাস ঠিক থাকে)।
      if (FeatureFlags.adhkar || FeatureFlags.reviewPreview)
        _MoreItem(
          KnowledgeScreenStrings.adhkarTitle,
          Icons.record_voice_over_outlined,
          builder: (BuildContext context) => const KnowledgeListScreen(
            category: KnowledgeCategory.adhkar,
            title: KnowledgeScreenStrings.adhkarTitle,
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabMore)),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 1),
        itemBuilder: (BuildContext context, int i) {
          final _MoreItem item = items[i];
          return ListTile(
            leading: Icon(item.icon),
            title: Text(item.title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: item.builder ??
                      (BuildContext context) =>
                          PlaceholderScreen(title: item.title, icon: item.icon),
                ),
              );
            },
          );
        },
      ),
    );
  }
}