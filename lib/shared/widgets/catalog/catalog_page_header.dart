import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_button.dart';
import 'catalog_models.dart';
import 'catalog_stat_card.dart';

class CatalogPageHeader extends StatelessWidget {
  const CatalogPageHeader({
    required this.title,
    required this.description,
    required this.totalLabel,
    required this.totalValue,
    required this.onRefresh,
    required this.stats,
    super.key,
  });

  final String title;
  final String description;
  final String totalLabel;
  final int totalValue;
  final VoidCallback onRefresh;
  final List<CatalogStat> stats;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        boxShadow:
            colors.brightness == Brightness.light ? DelfosShadows.subtle : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < DelfosBreakpoints.mobile;
              final titleBlock = _HeaderTitle(
                title: title,
                description: description,
              );
              final actions = _HeaderActions(
                totalLabel: totalLabel,
                totalValue: totalValue,
                onRefresh: onRefresh,
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleBlock,
                    const SizedBox(height: DelfosSpacing.md),
                    actions,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: titleBlock),
                  const SizedBox(width: DelfosSpacing.lg),
                  actions,
                ],
              );
            },
          ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                final minWidth =
                    constraints.maxWidth < DelfosBreakpoints.tablet ? 180 : 210;
                final columns = (constraints.maxWidth / minWidth)
                    .floor()
                    .clamp(1, stats.length)
                    .toInt();

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: stats.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: DelfosSpacing.sm,
                    mainAxisSpacing: DelfosSpacing.sm,
                    mainAxisExtent: 112,
                  ),
                  itemBuilder: (context, index) {
                    return CatalogStatCard(stat: stats[index]);
                  },
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: DelfosTypography.titleWeight,
              ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Text(
          description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _HeaderActions extends StatelessWidget {
  const _HeaderActions({
    required this.totalLabel,
    required this.totalValue,
    required this.onRefresh,
  });

  final String totalLabel;
  final int totalValue;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: DelfosSpacing.sm,
      runSpacing: DelfosSpacing.sm,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.md,
            vertical: DelfosSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                totalLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Text(
                '$totalValue',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: DelfosTypography.titleWeight,
                    ),
              ),
            ],
          ),
        ),
        DelfosButton(
          label: 'Atualizar',
          icon: Icons.refresh,
          onPressed: onRefresh,
          variant: DelfosButtonVariant.secondary,
        ),
      ],
    );
  }
}
