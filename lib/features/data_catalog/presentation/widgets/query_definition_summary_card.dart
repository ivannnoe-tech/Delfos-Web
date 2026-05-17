import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/semantic_lineage_view.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/template/template_readiness_card.dart';
import '../../../../shared/widgets/template/template_status_badge.dart';
import 'dashboard_definition_form_controls.dart';

/// Visual summary of a query definition being built. Renders at the
/// "Resumo" tab of the semantic analytics builder, giving the user a
/// consolidated snapshot of identity, structure, dataset binding, temporal
/// configuration, and data lineage.
class QueryDefinitionSummaryCard extends StatelessWidget {
  const QueryDefinitionSummaryCard({
    required this.queryKey,
    required this.name,
    required this.datasetName,
    required this.datasetKey,
    required this.status,
    required this.type,
    required this.metricCount,
    required this.dimensionCount,
    required this.filterCount,
    required this.sortCount,
    required this.timeField,
    required this.granularities,
    required this.hasDataset,
    super.key,
  });

  final String queryKey;
  final String name;
  final String? datasetName;
  final String? datasetKey;
  final String status;
  final String type;
  final int metricCount;
  final int dimensionCount;
  final int filterCount;
  final int sortCount;
  final String? timeField;
  final List<String> granularities;
  final bool hasDataset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = colors.onSurfaceVariant;

    final templateCriteria = TemplateReadinessCard.forQuery(
      name: name,
      description: null,
      status: status,
      metricCount: metricCount,
      dimensionCount: dimensionCount,
      datasetId: hasDataset ? (datasetKey ?? 'dataset') : '',
      tags: const [],
    );
    final templateLevel = TemplateReadinessCard.computeLevel(templateCriteria);
    final templateBadge = switch (templateLevel) {
      TemplateReadinessLevel.notRecommended => TemplateBadgeKind.needsReview,
      TemplateReadinessLevel.almostReady => TemplateBadgeKind.draftTemplate,
      TemplateReadinessLevel.templateReady ||
      TemplateReadinessLevel.templatePremium =>
        TemplateBadgeKind.templateReady,
    };

    return DashboardDefinitionFormBlock(
      title: 'Resumo da definicao',
      children: [
        // -- Header ----------------------------------------------------------
        Row(
          children: [
            const CatalogIconWrap(
              icon: Icons.analytics,
              tone: CatalogBadgeTone.primary,
            ),
            const SizedBox(width: DelfosSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: DelfosTypography.titleWeight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    queryKey,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: muted,
                      fontFamily: 'monospace',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            CatalogBadge(
              label: status,
              tone: statusTone(status),
              compact: true,
            ),
            CatalogBadge(
              label: type,
              tone: CatalogBadgeTone.info,
              compact: true,
            ),
            GovernanceStatusBadge(status: status, compact: true),
            TemplateStatusBadge(kind: templateBadge, compact: true),
          ],
        ),

        const SizedBox(height: DelfosSpacing.md),
        Divider(height: 1, color: colors.outlineVariant),
        const SizedBox(height: DelfosSpacing.md),

        // -- Counts ----------------------------------------------------------
        Wrap(
          spacing: DelfosSpacing.lg,
          runSpacing: DelfosSpacing.xs,
          children: [
            _StatItem(icon: Icons.bar_chart, label: '$metricCount metricas'),
            _StatItem(
              icon: Icons.straighten,
              label: '$dimensionCount dimensoes',
            ),
            _StatItem(icon: Icons.filter_list, label: '$filterCount filtros'),
            _StatItem(icon: Icons.sort, label: '$sortCount ordenacoes'),
          ],
        ),

        const SizedBox(height: DelfosSpacing.md),
        Divider(height: 1, color: colors.outlineVariant),
        const SizedBox(height: DelfosSpacing.md),

        // -- Dataset ---------------------------------------------------------
        if (hasDataset)
          _InfoRow(
            icon: Icons.dataset,
            color: colors.primary,
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Dataset: '),
                  TextSpan(
                    text: datasetName ?? '-',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (datasetKey != null) ...[
                    const TextSpan(text: ' ('),
                    TextSpan(
                      text: datasetKey,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    const TextSpan(text: ')'),
                  ],
                ],
              ),
              style: theme.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          )
        else
          _InfoRow(
            icon: Icons.warning_amber,
            color: theme.brightness == Brightness.dark
                ? DelfosColors.warningDark
                : DelfosColors.warning,
            child: Text(
              'Nenhum dataset vinculado',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.brightness == Brightness.dark
                    ? DelfosColors.warningDark
                    : DelfosColors.warning,
              ),
            ),
          ),

        // -- Time ------------------------------------------------------------
        if (timeField != null) ...[
          const SizedBox(height: DelfosSpacing.xs),
          _InfoRow(
            icon: Icons.schedule,
            color: muted,
            child: Text(
              'Campo temporal: $timeField',
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (granularities.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.xxs),
            Padding(
              padding: const EdgeInsets.only(left: DelfosSpacing.lg),
              child: Text(
                'Granularidades: ${granularities.join(', ')}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
          ],
        ],

        const SizedBox(height: DelfosSpacing.md),
        Divider(height: 1, color: colors.outlineVariant),
        const SizedBox(height: DelfosSpacing.md),

        // -- Lineage ---------------------------------------------------------
        SemanticLineageView(
          steps: SemanticLineageView.forDataset(
            datasetName: datasetName ?? 'Não vinculado',
            fieldMappingCount: 0,
            queryCount: 1,
            dashboardCount: 0,
          ),
          compact: true,
        ),

        const SizedBox(height: DelfosSpacing.sm),
        SemanticQualityIndicator(
          criteria: [
            QualityCriterion(label: 'Nome definido', met: name.isNotEmpty),
            QualityCriterion(label: 'Dataset vinculado', met: hasDataset),
            QualityCriterion(
              label: 'Métricas declaradas',
              met: metricCount > 0,
            ),
            QualityCriterion(
              label: 'Dimensões declaradas',
              met: dimensionCount > 0,
            ),
          ],
          compact: true,
        ),

        const SizedBox(height: DelfosSpacing.sm),
        TemplateReadinessCard(
          criteria: templateCriteria,
          assetLabel: 'query',
          compact: true,
        ),

        const SizedBox(height: DelfosSpacing.md),
        Divider(height: 1, color: colors.outlineVariant),
        const SizedBox(height: DelfosSpacing.sm),

        // -- Footer ----------------------------------------------------------
        Text(
          'Definicao declarativa — sem execucao real nesta fase.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: muted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: DelfosIconSizes.sm, color: muted),
        const SizedBox(width: DelfosSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.color,
    required this.child,
  });

  final IconData icon;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: DelfosIconSizes.sm, color: color),
        const SizedBox(width: DelfosSpacing.xs),
        Expanded(child: child),
      ],
    );
  }
}
