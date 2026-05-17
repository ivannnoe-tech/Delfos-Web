import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// A single declarative fact shown inside [TemplatePreviewCard].
class TemplatePreviewItem {
  const TemplatePreviewItem({
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;
}

/// Declarative, metadata-only preview of how an asset could behave as a
/// template.
///
/// This never produces a real template, import/export or engine output —
/// it only renders existing metadata as a "what you would reuse" summary.
class TemplatePreviewCard extends StatelessWidget {
  const TemplatePreviewCard({
    required this.title,
    required this.items,
    this.warnings = const [],
    this.domainLabel,
    super.key,
  });

  final String title;
  final List<TemplatePreviewItem> items;
  final List<String> warnings;
  final String? domainLabel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final surfaceColor =
        dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final mutedSurface =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;
    final borderColor =
        dark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final accent = dark ? DelfosColors.primaryDark : DelfosColors.primary;
    final warnColor = dark ? DelfosColors.warningDark : DelfosColors.warning;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.preview_outlined,
                size: DelfosIconSizes.md,
                color: accent,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (domainLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DelfosSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: mutedSurface,
                    borderRadius: BorderRadius.circular(DelfosRadius.sm),
                  ),
                  child: Text(
                    domainLabel!,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              for (final item in items)
                _PreviewTile(
                  item: item,
                  surface: mutedSurface,
                  textColor: textColor,
                  mutedColor: mutedColor,
                ),
            ],
          ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.sm),
            for (final warning in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_outlined,
                      size: DelfosIconSizes.xs,
                      color: warnColor,
                    ),
                    const SizedBox(width: DelfosSpacing.xxs),
                    Expanded(
                      child: Text(
                        warning,
                        style: TextStyle(color: warnColor, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: DelfosSpacing.sm),
          Text(
            'Preview declarativo — não gera template real nem import/export.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({
    required this.item,
    required this.surface,
    required this.textColor,
    required this.mutedColor,
  });

  final TemplatePreviewItem item;
  final Color surface;
  final Color textColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 156,
      padding: const EdgeInsets.all(DelfosSpacing.xs),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (item.icon != null) ...[
                Icon(item.icon, size: DelfosIconSizes.xs, color: mutedColor),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
