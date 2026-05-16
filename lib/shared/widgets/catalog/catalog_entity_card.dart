import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_badge.dart';
import 'catalog_models.dart';

class CatalogEntityCard extends StatelessWidget {
  const CatalogEntityCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.description,
    this.badges = const [],
    this.metrics = const [],
    this.tags = const [],
    this.isSelected = false,
    this.onTrailingAction,
    this.trailingActionTooltip = 'Abrir',
    super.key,
  });

  final String title;
  final String subtitle;
  final String? description;
  final List<Widget> badges;
  final List<CatalogMetric> metrics;
  final List<String> tags;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onTrailingAction;
  final String trailingActionTooltip;

  @override
  Widget build(BuildContext context) {
    // Flat at rest; hover lifts the card with a primary border and a light
    // shadow (reference `.report-card:hover`). Selection keeps the border.
    return _HoverableSurface(
      selected: isSelected,
      onTap: onTap,
      child: Padding(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < DelfosBreakpoints.mobile
                ? DelfosSpacing.sm
                : DelfosSpacing.md,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              final summary = _EntitySummary(
                title: title,
                subtitle: subtitle,
                description: description,
                badges: badges,
                tags: tags,
              );
              final metricStrip = _MetricStrip(metrics: metrics);
              final trailingAction = _TrailingAction(
                tooltip: trailingActionTooltip,
                onPressed: onTrailingAction,
                visible: onTrailingAction != null || !compact,
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    summary,
                    if (metrics.isNotEmpty || onTrailingAction != null) ...[
                      const SizedBox(height: DelfosSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (metrics.isNotEmpty)
                            Expanded(child: metricStrip)
                          else
                            const Spacer(),
                          if (onTrailingAction != null) ...[
                            const SizedBox(width: DelfosSpacing.xs),
                            trailingAction,
                          ],
                        ],
                      ),
                    ],
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: summary),
                  if (metrics.isNotEmpty) ...[
                    const SizedBox(width: DelfosSpacing.lg),
                    SizedBox(width: 300, child: metricStrip),
                  ],
                  const SizedBox(width: DelfosSpacing.sm),
                  trailingAction,
                ],
              );
            },
          ),
        ),
    );
  }
}

/// Bordered surface for catalog list cards. Flat at rest; on hover it lifts
/// with a primary border and a light shadow (reference `.report-card:hover`).
class _HoverableSurface extends StatefulWidget {
  const _HoverableSurface({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_HoverableSurface> createState() => _HoverableSurfaceState();
}

class _HoverableSurfaceState extends State<_HoverableSurface> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(DelfosRadius.md);
    final active = widget.selected || _hovered;

    return Material(
      color: widget.selected
          ? colors.primary.withValues(alpha: 0.04)
          : colors.surface,
      elevation: _hovered && !widget.selected ? 2 : 0,
      shadowColor: colors.shadow,
      animationDuration: DelfosDurations.fast,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: active ? colors.primary : colors.outlineVariant,
          width: widget.selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onHover: (value) => setState(() => _hovered = value),
        hoverColor: Colors.transparent,
        focusColor: colors.primary.withValues(alpha: DelfosOpacity.selected),
        splashColor: colors.primary.withValues(alpha: DelfosOpacity.pressed),
        onTap: widget.onTap,
        child: widget.child,
      ),
    );
  }
}

class _TrailingAction extends StatelessWidget {
  const _TrailingAction({
    required this.tooltip,
    required this.onPressed,
    required this.visible,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (!visible) {
      return const SizedBox.shrink();
    }

    if (onPressed == null) {
      return SizedBox(
        width: 40,
        height: 40,
        child: Icon(
          Icons.chevron_right,
          color: colors.onSurfaceVariant,
          size: 20,
        ),
      );
    }

    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: const Icon(Icons.chevron_right),
        color: colors.onSurfaceVariant,
      ),
    );
  }
}

class _EntitySummary extends StatelessWidget {
  const _EntitySummary({
    required this.title,
    required this.subtitle,
    required this.badges,
    required this.tags,
    this.description,
  });

  final String title;
  final String subtitle;
  final String? description;
  final List<Widget> badges;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackBadges = constraints.maxWidth < 560;

        final textBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: stackBadges ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xxs),
            SelectableText(
              subtitle,
              maxLines: 2,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        );

        final badgeWrap = Wrap(
          alignment: stackBadges ? WrapAlignment.start : WrapAlignment.end,
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: badges,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stackBadges) ...[
              textBlock,
              if (badges.isNotEmpty) ...[
                const SizedBox(height: DelfosSpacing.sm),
                badgeWrap,
              ],
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: textBlock),
                  if (badges.isNotEmpty) ...[
                    const SizedBox(width: DelfosSpacing.sm),
                    Flexible(child: badgeWrap),
                  ],
                ],
              ),
            if (description != null && description!.trim().isNotEmpty) ...[
              const SizedBox(height: DelfosSpacing.sm),
              Text(
                description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
            if (tags.isNotEmpty) ...[
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.xs,
                runSpacing: DelfosSpacing.xs,
                children: [
                  for (final tag in tags.take(6))
                    CatalogBadge(
                      label: tag,
                      tone: CatalogBadgeTone.neutral,
                      compact: true,
                    ),
                  if (tags.length > 6)
                    CatalogBadge(
                      label: '+${tags.length - 6}',
                      tone: CatalogBadgeTone.neutral,
                      compact: true,
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _MetricStrip extends StatelessWidget {
  const _MetricStrip({required this.metrics});

  final List<CatalogMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: DelfosSpacing.sm,
      runSpacing: DelfosSpacing.sm,
      children: [
        for (final metric in metrics)
          Container(
            constraints: const BoxConstraints(
              minWidth: 84,
              maxWidth: 116,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: DelfosSpacing.sm,
              vertical: DelfosSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  metric.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: DelfosTypography.titleWeight,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
