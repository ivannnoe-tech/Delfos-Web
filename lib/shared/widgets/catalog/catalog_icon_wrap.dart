import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_models.dart';

/// Tonal icon chip used as the leading element of catalog entity rows and
/// detail panels.
///
/// Mirrors the canonical visual reference (`docs/visual-reference/`
/// `.entity-row .icon-wrap`): a small rounded square on a solid tonal surface
/// with a matching foreground glyph. The neutral tone keeps a hairline border;
/// coloured tones drop the border, exactly like the reference.
class CatalogIconWrap extends StatelessWidget {
  const CatalogIconWrap({
    required this.icon,
    this.tone = CatalogBadgeTone.neutral,
    this.size = 36,
    super.key,
  });

  final IconData icon;
  final CatalogBadgeTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final neutral = tone == CatalogBadgeTone.neutral;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _surface(colors),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: neutral ? Border.all(color: colors.outlineVariant) : null,
      ),
      child: Icon(
        icon,
        size: size * 0.5,
        color: _foreground(colors),
      ),
    );
  }

  Color _foreground(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (tone) {
      CatalogBadgeTone.primary => colors.primary,
      CatalogBadgeTone.success =>
        dark ? DelfosColors.successDark : DelfosColors.success,
      CatalogBadgeTone.warning =>
        dark ? DelfosColors.warningDark : DelfosColors.warning,
      CatalogBadgeTone.danger => colors.error,
      CatalogBadgeTone.info => colors.tertiary,
      CatalogBadgeTone.neutral => colors.onSurfaceVariant,
    };
  }

  /// Solid tonal surface for the chip (reference `.icon-wrap.*`).
  Color _surface(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (tone) {
      CatalogBadgeTone.primary =>
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      CatalogBadgeTone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      CatalogBadgeTone.warning =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      CatalogBadgeTone.danger =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      CatalogBadgeTone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      CatalogBadgeTone.neutral =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }
}
