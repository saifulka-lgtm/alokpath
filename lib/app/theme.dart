import 'package:flutter/material.dart';

/// অস্থায়ী রং। অনুমোদিত রঙের তালিকা পেলে এখানে বদলাব।
class AppColors {
  AppColors._();

  static const Color green = Color(0xFF1B6B45);
  static const Color cream = Color(0xFFFAF6EC);
}

/// হালকা থিম।
ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(seedColor: AppColors.green);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      centerTitle: true,
    ),
  );
}

/// ডার্ক থিম: ফোন ডার্ক মোডে থাকলে ব্যবহার হয়।
ThemeData buildDarkTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: Brightness.dark,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surfaceContainer,
      foregroundColor: scheme.onSurface,
      centerTitle: true,
    ),
  );
}