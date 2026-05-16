import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_models.dart';

class CatalogStatCard extends StatelessWidget {
  const CatalogStatCard({
    required this.stat,
    super.key,
  });

  final CatalogStat stat;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Flat surface card with a hairline border (reference `.kpi`) — no
    // resting shadow; the tinted icon chip uses a solid tonal surface.
    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Row(
        children: [
          if (stat.icon != null) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _toneSurface(colors),
                borderRadius: BorderRadius.circular(DelfosRadius.sm),
              ),
              child: Icon(
                stat.icon,
                color: _toneColor(colors),
                size: 17,
              ),
            ),
            const SizedBox(width: DelfosSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: DelfosSpacing.xxs),
                Text(
                  stat.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: DelfosTypography.titleWeight,
                      ),
                ),
                if (stat.description != null) ...[
                  const SizedBox(height: DelfosSpacing.xxs),
                  Text(
                    stat.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _toneColor(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (stat.tone) {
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

  /// Solid tonal surface for the icon chip (reference `.kpi-icon.*`).
  Color _toneSurface(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (stat.tone) {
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
