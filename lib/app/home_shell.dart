import 'package:flutter/material.dart';

import 'package:alokpath/features/dua/presentation/dua_screen.dart';
import 'package:alokpath/features/prayer/presentation/prayer_screen.dart';
import 'package:alokpath/features/qibla/presentation/qibla_screen.dart';
import 'package:alokpath/features/quran/presentation/quran_screen.dart';
import 'package:alokpath/features/settings/presentation/more_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';

/// কিবলা ট্যাবের ক্রম (নিচের ৫টি ট্যাবের চতুর্থটি)।
const int _qiblaTabIndex = 3;

/// অ্যাপের মূল কাঠামো: ওপরে স্ক্রিন, নিচে ৫টি ট্যাব।
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          const PrayerScreen(),
          const QuranScreen(),
          const DuaScreen(),
          // কিবলা ট্যাব খোলা থাকলেই কম্পাস সেন্সর চলে।
          QiblaScreen(active: _index == _qiblaTabIndex),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.access_time),
            label: AppStrings.tabPrayer,
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: AppStrings.tabQuran,
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: AppStrings.tabDua,
          ),
          NavigationDestination(
            icon: Icon(Icons.explore),
            label: AppStrings.tabQibla,
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            label: AppStrings.tabMore,
          ),
        ],
      ),
    );
  }
}