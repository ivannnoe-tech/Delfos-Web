import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_models.dart';

class CatalogBadge extends StatelessWidget {
  const CatalogBadge({
    required this.label,
    this.tone = CatalogBadgeTone.neutral,
    this.icon,
    this.compact = false,
    super.key,
  });

  final String label;
  final CatalogBadgeTone tone;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = _foreground(colors);
    final background = foreground.withValues(alpha: DelfosOpacity.hover);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
        vertical: compact ? 3 : DelfosSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(
          color: foreground.withValues(alpha: DelfosOpacity.selected),
        ),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 13 : 14, color: foreground),
            const SizedBox(width: DelfosSpacing.xxs),
          ],
          if (label.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: DelfosTypography.labelWeight,
                    ),
              ),
            ),
        ],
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
}
