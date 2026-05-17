import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/template/reusable_block_chip.dart';
import '../../../../shared/widgets/template/safe_duplicate_hint.dart';
import '../../../../shared/widgets/template/template_dependency_summary.dart';
import '../../../../shared/widgets/template/template_domain_chip.dart';
import '../../../../shared/widgets/template/template_preview_card.dart';
import '../../../../shared/widgets/template/template_readiness_card.dart';
import '../../../../shared/widgets/template/template_recommendation_hints.dart';
import '../../../../shared/widgets/template/template_status_badge.dart';
import '../../../data_catalog/domain/query_definition.dart';
import 'template_section_badges.dart';

/// Composes the declarative "Templates" content for a query definition.
///
/// Metadata-only — no SQL, no execution, no template engine.
class QueryTemplateSection extends StatelessWidget {
  const QueryTemplateSection({required this.definition, super.key});

  final QueryDefinition definition;

  /// Deterministic visualization guess from the metric/dimension shape.
  ({String label, ReusableBlockKind block}) _shape() {
    final m = definition.metricCount;
    final d = definition.dimensionCount;
    if (definition.timeField != null && m >= 1) {
      return (label: 'Série temporal', block: ReusableBlockKind.timeSeries);
    }
    if (m == 1 && d == 0) {
      return (label: 'KPI', block: ReusableBlockKind.kpi);
    }
    if (m >= 1 && d == 1) {
      return (label: 'Ranking', block: ReusableBlockKind.ranking);
    }
    if (m >= 1 && d >= 2) {
      return (label: 'Tabela', block: ReusableBlockKind.table);
    }
    return (label: 'Indefinida', block: ReusableBlockKind.table);
  }

  @override
  Widget build(BuildContext context) {
    final criteria = TemplateReadinessCard.forQuery(
      name: definition.name,
      description: definition.description,
      status: definition.status,
      metricCount: definition.metricCount,
      dimensionCount: definition.dimensionCount,
      datasetId: definition.datasetId,
      tags: definition.tags,
    );
    final level = TemplateReadinessCard.computeLevel(criteria);
    final domain = TemplateDomainChip.suggestDomain(
      name: definition.name,
      description: definition.description,
      tags: definition.tags,
    );
    final hasDataset = definition.datasetId.trim().isNotEmpty;
    final badges = templateBadgesFor(
      level: level,
      domain: domain,
      status: definition.status,
      requiresMapping: !hasDataset,
    );
    final shape = _shape();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            for (final kind in badges) TemplateStatusBadge(kind: kind),
            TemplateDomainChip(domain: domain, suggested: true),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        TemplateReadinessCard(criteria: criteria, assetLabel: 'query'),
        const SizedBox(height: DelfosSpacing.md),
        TemplatePreviewCard(
          title: 'Preview como template',
          domainLabel: TemplateDomainChip.labelFor(domain),
          items: [
            TemplatePreviewItem(
              label: 'Dataset base',
              value: hasDataset ? definition.datasetId : 'Não vinculado',
              icon: Icons.storage_outlined,
            ),
            TemplatePreviewItem(
              label: 'Métricas',
              value: '${definition.metricCount}',
              icon: Icons.functions_outlined,
            ),
            TemplatePreviewItem(
              label: 'Dimensões',
              value: '${definition.dimensionCount}',
              icon: Icons.category_outlined,
            ),
            TemplatePreviewItem(
              label: 'Filtros',
              value: '${definition.filterCount}',
              icon: Icons.filter_alt_outlined,
            ),
            TemplatePreviewItem(
              label: 'Visualização sugerida',
              value: shape.label,
              icon: Icons.insights_outlined,
            ),
          ],
          warnings: [
            if (!hasDataset)
              'Sem dataset vinculado — query não é reaproveitável.',
            if (definition.metricCount == 0) 'Sem métricas declaradas.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        const _BlockLabel(label: 'Blocos reutilizáveis'),
        const SizedBox(height: DelfosSpacing.xs),
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            ReusableBlockChip(kind: shape.block),
            if (definition.filterCount > 0)
              ReusableBlockChip(
                kind: ReusableBlockKind.filterGroup,
                count: definition.filterCount,
              ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        TemplateDependencySummary(
          dependencies: [
            TemplateDependency(
              kind: TemplateDependencyKind.dataset,
              label: 'Dataset',
              value: hasDataset ? definition.datasetId : 'Não vinculado',
              satisfied: hasDataset,
            ),
            const TemplateDependency(
              kind: TemplateDependencyKind.fieldMapping,
              label: 'Field mappings',
              value: 'Revisar mapeamentos ao reutilizar',
            ),
          ],
          warnings: [
            if (!hasDataset)
              'Vincule um dataset antes de reutilizar esta query.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        SafeDuplicateHint(
          includes: const [
            'Métricas e dimensões declaradas',
            'Filtros e ordenações',
            'Configuração temporal',
          ],
          excludes: const [
            'Identificadores e tenant',
            'Responsável e auditoria',
            'Execução e dados reais',
          ],
          dependencies: [
            if (hasDataset) 'Dataset ${definition.datasetId}',
          ],
          warnings: [
            if (!hasDataset) 'Sem dataset não é possível reutilizar.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        const _BlockLabel(label: 'Recomendações'),
        const SizedBox(height: DelfosSpacing.xs),
        TemplateRecommendationHints(
          hints: TemplateRecommendationHints.forQuery(
            description: definition.description,
            status: definition.status,
            metricCount: definition.metricCount,
            dimensionCount: definition.dimensionCount,
            filterCount: definition.filterCount,
            datasetId: definition.datasetId,
            tags: definition.tags,
          ),
        ),
      ],
    );
  }
}

class _BlockLabel extends StatelessWidget {
  const _BlockLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? DelfosColors.darkMutedText
        : DelfosColors.lightMutedText;
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: muted,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}
