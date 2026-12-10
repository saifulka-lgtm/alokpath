import 'package:flutter/material.dart';

import 'package:alokpath/l10n/app_strings.dart';

/// যে অংশ এখনো তৈরি হয়নি, সেখানে এই খালি স্ক্রিন দেখানো হয়।
/// একটি অংশ বানানো হলে তার জায়গা থেকে এটি সরে যাবে।
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: scheme.primary),
              const SizedBox(height: 16),
              Text(
                AppStrings.notBuiltYet,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}