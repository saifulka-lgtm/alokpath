import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/app/feature_flags.dart';
import 'package:alokpath/features/knowledge/presentation/review_overlay.dart';
import 'package:alokpath/app/home_shell.dart';
import 'package:alokpath/app/theme.dart';
import 'package:alokpath/features/onboarding/presentation/onboarding_gate.dart';
import 'package:alokpath/l10n/app_strings.dart';

class AlokpathApp extends StatelessWidget {
  const AlokpathApp({
    super.key,
    required this.services,
    this.showOnboarding = false,
  });

  final AppServices services;

  /// প্রথমবার অ্যাপ খুললে true (main.dart ঠিক করে দেয়)।
  final bool showOnboarding;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          services.settings,
          services.themeMode,
        ]),
        builder: (BuildContext context, Widget? _) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            navigatorKey: FeatureFlags.reviewPreview ? reviewNavigatorKey : null,
            theme: buildAppTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: services.themeMode.mode,
            // লেখার আকারের সেটিং: ফোনের নিজস্ব আকারের সাথে গুণ হয়।
            builder: (BuildContext context, Widget? child) {
              final MediaQueryData mq = MediaQuery.of(context);
              final double system = mq.textScaler.scale(1.0);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(system * services.settings.textScale),
                ),
                child: FeatureFlags.reviewPreview
                ? ReviewOverlay(child: child ?? const SizedBox.shrink())
                : (child ?? const SizedBox.shrink()),
              );
            },
            home: OnboardingGate(
              showIntro: showOnboarding,
              child: const HomeShell(),
            ),
          );
        },
      ),
    );
  }
}