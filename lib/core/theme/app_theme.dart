import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
      fontFamily: GoogleFonts.inter().fontFamily,
      fontFamilyFallback: const ['Inter', 'Arial', 'sans-serif'],
      focusColor: colorScheme.primary.withValues(alpha: DelfosOpacity.selected),
      textTheme: _textTheme(colorScheme),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
        titleTextStyle: _textTheme(colorScheme).titleMedium,
        shape: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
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
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: colorScheme.outlineVariant),
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.md,
            vertical: DelfosSpacing.sm,
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: colorScheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.sm,
            vertical: DelfosSpacing.xs,
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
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
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.lg),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme colorScheme) {
    // Inter is the canonical premium typeface (docs/visual-reference/).
    // Build on GoogleFonts.interTextTheme so every style carries Inter, then
    // copyWith on the Inter-backed styles to keep the family on each override.
    final base = GoogleFonts.interTextTheme(Typography.material2021().black)
        .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );

    TextStyle? title(TextStyle? style) => style?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: DelfosTypography.titleWeight,
          letterSpacing: DelfosTypography.bodyLetterSpacing,
        );

    TextStyle? label(TextStyle? style, {Color? color}) => style?.copyWith(
          color: color ?? colorScheme.onSurface,
          fontWeight: DelfosTypography.labelWeight,
          letterSpacing: DelfosTypography.bodyLetterSpacing,
        );

    return base.copyWith(
      headlineSmall: title(base.headlineSmall),
      titleLarge: title(base.titleLarge),
      titleMedium: label(base.titleMedium),
      titleSmall: label(base.titleSmall),
      labelLarge: label(base.labelLarge),
      labelMedium: label(base.labelMedium, color: colorScheme.onSurfaceVariant),
      labelSmall: label(base.labelSmall, color: colorScheme.onSurfaceVariant),
    );
  }
}
