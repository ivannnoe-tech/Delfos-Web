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
      tertiary: DelfosColors.info,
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
      secondary: DelfosColors.secondaryDark,
      tertiary: DelfosColors.infoDark,
      surface: DelfosColors.darkSurface,
      error: DelfosColors.dangerDark,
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
      focusColor: colorScheme.primary.withValues(alpha: DelfosOpacity.selected),
      textTheme: _textTheme(colorScheme),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.md),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DelfosSpacing.md,
          vertical: DelfosSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.md,
            vertical: DelfosSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.md,
            vertical: DelfosSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.sm,
            vertical: DelfosSpacing.xs,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        labelStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontWeight: DelfosTypography.labelWeight,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor:
            WidgetStatePropertyAll(colorScheme.surfaceContainerLow),
        headingTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: DelfosTypography.labelWeight,
        ),
        dataTextStyle: TextStyle(color: colorScheme.onSurface),
        dividerThickness: 0.6,
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme colorScheme) {
    return Typography.material2021()
        .black
        .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        )
        .copyWith(
          headlineSmall: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: DelfosTypography.titleWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
          titleLarge: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: DelfosTypography.titleWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
          titleMedium: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: DelfosTypography.labelWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
          titleSmall: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: DelfosTypography.labelWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
          labelLarge: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: DelfosTypography.labelWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
          labelMedium: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontWeight: DelfosTypography.labelWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
          labelSmall: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontWeight: DelfosTypography.labelWeight,
            letterSpacing: DelfosTypography.bodyLetterSpacing,
          ),
        );
  }
}
