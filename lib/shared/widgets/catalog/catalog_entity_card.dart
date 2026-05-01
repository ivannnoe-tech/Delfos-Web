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
    final colors = Theme.of(context).colorScheme;
    final borderColor = isSelected ? colors.primary : colors.outlineVariant;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        side: BorderSide(
          color: borderColor,
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DelfosSpacing.md),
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
                          trailingAction,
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
      ),
    );
  }
}

class _TrailingAction extends StatelessWidget {
  const _TrailingAction({
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (onPressed == null) {
      return Icon(
        Icons.chevron_right,
        color: colors.onSurfaceVariant,
        size: 20,
      );
    }

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: const Icon(Icons.chevron_right),
      color: colors.onSurfaceVariant,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: DelfosSpacing.xxs),
                  SelectableText(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            if (badges.isNotEmpty) ...[
              const SizedBox(width: DelfosSpacing.sm),
              Flexible(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: DelfosSpacing.xs,
                  runSpacing: DelfosSpacing.xs,
                  children: badges,
                ),
              ),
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
            width: 88,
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
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
