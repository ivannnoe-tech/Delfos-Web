import 'package:flutter/material.dart';

import 'tokens.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: DelfosColors.primary,
      brightness: Brightness.light,
      primary: DelfosColors.primary,
      secondary: DelfosColors.secondary,
      surface: DelfosColors.lightSurface,
      error: DelfosColors.danger,
    );

    return _base(colorScheme).copyWith(
      scaffoldBackgroundColor: DelfosColors.lightBackground,
      dividerColor: DelfosColors.lightBorder,
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: DelfosColors.primaryDark,
      brightness: Brightness.dark,
      primary: DelfosColors.primaryDark,
      secondary: DelfosColors.secondary,
      surface: DelfosColors.darkSurface,
      error: DelfosColors.danger,
    );

    return _base(colorScheme).copyWith(
      scaffoldBackgroundColor: DelfosColors.darkBackground,
      dividerColor: DelfosColors.darkBorder,
    );
  }

  static ThemeData _base(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      visualDensity: VisualDensity.standard,
      fontFamilyFallback: const ['Arial', 'sans-serif'],
      focusColor: colorScheme.primary.withValues(alpha: 0.16),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.md),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
        ),
      ),
    );
  }
}
