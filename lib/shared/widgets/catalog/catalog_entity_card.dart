import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_badge.dart';
import 'catalog_icon_wrap.dart';
import 'catalog_models.dart';

/// Dense list row / card for catalog entities.
///
/// Composition follows the canonical visual reference
/// (`docs/visual-reference/delfos-app.html` `.entity-row`): an optional tonal
/// [leadingIcon] chip, a title line with badges, a mono [keyMono] code line and
/// an inline dot-separated [metaItems] line. The legacy [metrics] strip is kept
/// as a fallback for screens not yet migrated to [metaItems].
class CatalogEntityCard extends StatelessWidget {
  const CatalogEntityCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.description,
    this.badges = const [],
    this.metrics = const [],
    this.metaItems = const [],
    this.tags = const [],
    this.keyMono,
    this.leadingIcon,
    this.leadingTone = CatalogBadgeTone.neutral,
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
  final List<CatalogMetaItem> metaItems;
  final List<String> tags;

  /// When provided, rendered as a mono code line under the title — mirrors
  /// the reference `.key-mono`. Use for canonical keys / identifiers.
  final String? keyMono;

  /// Optional leading tonal icon chip (reference `.icon-wrap`).
  final IconData? leadingIcon;
  final CatalogBadgeTone leadingTone;

  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onTrailingAction;
  final String trailingActionTooltip;

  @override
  Widget build(BuildContext context) {
    // Flat at rest; hover lifts the card with a primary border and a light
    // shadow (reference `.entity-row:hover`). Selection keeps the border.
    return _HoverableSurface(
      selected: isSelected,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal:
              MediaQuery.sizeOf(context).width < DelfosBreakpoints.mobile
                  ? DelfosSpacing.sm
                  : DelfosSpacing.md,
          vertical: DelfosSpacing.sm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            final summary = _EntitySummary(
              title: title,
              subtitle: subtitle,
              keyMono: keyMono,
              description: description,
              badges: badges,
              metaItems: metaItems,
              tags: tags,
            );
            final metricStrip = _MetricStrip(metrics: metrics);
            final trailingAction = _TrailingAction(
              tooltip: trailingActionTooltip,
              onPressed: onTrailingAction,
              visible: onTrailingAction != null || !compact,
            );
            final leading = leadingIcon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: DelfosSpacing.sm),
                    child: CatalogIconWrap(
                      icon: leadingIcon!,
                      tone: leadingTone,
                    ),
                  );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (leading != null) leading,
                      Expanded(child: summary),
                    ],
                  ),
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
                if (leading != null) leading,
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
/// with a primary border and a light shadow (reference `.entity-row:hover`).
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

    final bgColor = widget.selected
        ? colors.primary.withValues(alpha: 0.04)
        : _hovered
            ? colors.surfaceContainerLow
            : colors.surface;

    return AnimatedContainer(
      duration: DelfosDurations.fast,
      curve: DelfosCurves.defaultCurve,
      decoration: BoxDecoration(
        boxShadow: _hovered ? DelfosShadows.elevated : DelfosShadows.hairline,
        borderRadius: radius,
      ),
      child: Material(
        color: bgColor,
        elevation: 0,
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
        width: 36,
        height: 36,
        child: Icon(
          Icons.chevron_right,
          color: colors.onSurfaceVariant,
          size: 20,
        ),
      );
    }

    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: const Icon(Icons.chevron_right),
        color: colors.onSurfaceVariant,
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _EntitySummary extends StatelessWidget {
  const _EntitySummary({
    required this.title,
    required this.subtitle,
    required this.badges,
    required this.metaItems,
    required this.tags,
    this.keyMono,
    this.description,
  });

  final String title;
  final String subtitle;
  final String? keyMono;
  final String? description;
  final List<Widget> badges;
  final List<CatalogMetaItem> metaItems;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackBadges = constraints.maxWidth < 560;

        final titleText = Text(
          title,
          maxLines: stackBadges ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: DelfosTypography.titleWeight,
              ),
        );

        // Mono key line (reference `.key-mono`) or, when absent, the plain
        // subtitle. Either way it is the low-emphasis identifier under title.
        final keyLine = keyMono != null && keyMono!.trim().isNotEmpty
            ? SelectableText(
                keyMono!,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontFamily: 'monospace',
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              )
            : SelectableText(
                subtitle,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              );

        final textBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            titleText,
            const SizedBox(height: 2),
            keyLine,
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
            if (metaItems.isNotEmpty) ...[
              const SizedBox(height: DelfosSpacing.xs),
              _MetaLine(items: metaItems),
            ],
            if (description != null && description!.trim().isNotEmpty) ...[
              const SizedBox(height: DelfosSpacing.xs),
              Text(
                description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
            if (tags.isNotEmpty) ...[
              const SizedBox(height: DelfosSpacing.xs),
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

/// Inline, dot-separated meta-line (reference `.entity-row .meta-line`).
class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.items});

  final List<CatalogMetaItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        );

    final children = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      if (index > 0) {
        children.add(
          Text('·', style: style?.copyWith(color: colors.outline)),
        );
      }
      final item = items[index];
      children.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.icon != null) ...[
              Icon(item.icon, size: 13, color: colors.onSurfaceVariant),
              const SizedBox(width: 3),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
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
