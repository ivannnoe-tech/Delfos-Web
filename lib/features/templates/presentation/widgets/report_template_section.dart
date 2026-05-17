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
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../../report_definitions/domain/report_definition.dart';
import 'template_section_badges.dart';

/// Composes the declarative "Templates" content for a report definition.
///
/// Metadata-only — no export runtime, no template engine.
class ReportTemplateSection extends StatelessWidget {
  const ReportTemplateSection({
    required this.definition,
    this.query,
    this.dashboard,
    super.key,
  });

  final ReportDefinition definition;
  final QueryDefinition? query;
  final DashboardDefinition? dashboard;

  @override
  Widget build(BuildContext context) {
    final hasQuery = definition.queryDefinitionId != null;
    final hasDashboard = definition.dashboardDefinitionId != null;
    final criteria = TemplateReadinessCard.forReport(
      name: definition.name,
      description: definition.description,
      status: definition.status,
      sectionCount: definition.sectionCount,
      blockCount: definition.blockCount,
      hasQuery: hasQuery,
      tags: definition.tags,
    );
    final level = TemplateReadinessCard.computeLevel(criteria);
    final domain = TemplateDomainChip.suggestDomain(
      name: definition.name,
      description: definition.description,
      tags: definition.tags,
    );
    final badges = templateBadgesFor(
      level: level,
      domain: domain,
      status: definition.status,
      requiresMapping: !hasQuery,
    );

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
        TemplateReadinessCard(criteria: criteria, assetLabel: 'relatório'),
        const SizedBox(height: DelfosSpacing.md),
        TemplatePreviewCard(
          title: 'Preview como template',
          domainLabel: TemplateDomainChip.labelFor(domain),
          items: [
            TemplatePreviewItem(
              label: 'Seções',
              value: '${definition.sectionCount}',
              icon: Icons.article_outlined,
            ),
            TemplatePreviewItem(
              label: 'Blocos',
              value: '${definition.blockCount}',
              icon: Icons.widgets_outlined,
            ),
            TemplatePreviewItem(
              label: 'Query relacionada',
              value: query?.name ?? (hasQuery ? 'Não resolvida' : 'Nenhuma'),
              icon: Icons.query_stats_outlined,
            ),
            TemplatePreviewItem(
              label: 'Dashboard relacionado',
              value: dashboard?.name ??
                  (hasDashboard ? 'Não resolvido' : 'Nenhum'),
              icon: Icons.dashboard_outlined,
            ),
            const TemplatePreviewItem(
              label: 'Formato futuro',
              value: 'PDF / Excel / CSV',
              icon: Icons.picture_as_pdf_outlined,
            ),
          ],
          warnings: [
            if (!hasQuery)
              'Sem query vinculada — relatório não é reaproveitável.',
            if (definition.status == 'draft')
              'Relatório em draft — ainda depende de definições.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        const _BlockLabel(label: 'Blocos reutilizáveis'),
        const SizedBox(height: DelfosSpacing.xs),
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            if (definition.sectionCount > 0)
              ReusableBlockChip(
                kind: ReusableBlockKind.reportSection,
                count: definition.sectionCount,
              ),
            if (definition.blockCount > 0)
              ReusableBlockChip(
                kind: ReusableBlockKind.table,
                count: definition.blockCount,
              ),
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
              kind: TemplateDependencyKind.query,
              label: 'Query definition',
              value: query?.name ??
                  (hasQuery
                      ? definition.queryDefinitionId
                      : 'Nenhuma vinculada'),
              satisfied: hasQuery,
            ),
            TemplateDependency(
              kind: TemplateDependencyKind.dashboard,
              label: 'Dashboard definition',
              value: dashboard?.name ??
                  (hasDashboard
                      ? definition.dashboardDefinitionId
                      : 'Nenhum vinculado'),
              satisfied: true,
            ),
            TemplateDependency(
              kind: TemplateDependencyKind.dataset,
              label: 'Dataset resolvível',
              value: query?.datasetId ?? 'Depende da query',
              satisfied: query != null && query!.datasetId.isNotEmpty,
            ),
            TemplateDependency(
              kind: TemplateDependencyKind.variable,
              label: 'Parâmetros declarativos',
              value: '${definition.parameterCount} parâmetro(s)',
            ),
          ],
          warnings: [
            if (!hasQuery)
              'Vincule uma query para tornar o relatório reutilizável.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        SafeDuplicateHint(
          includes: const [
            'Seções e blocos declarativos',
            'Filtros e parâmetros',
            'Layout e opções de exportação declarativas',
          ],
          excludes: const [
            'Identificadores e tenant',
            'Responsável e auditoria',
            'Exportação e dados reais',
          ],
          dependencies: [
            if (hasQuery) 'Query vinculada',
            if (hasDashboard) 'Dashboard vinculado',
          ],
          warnings: [
            if (!hasQuery) 'Sem query o relatório não é reutilizável.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        const _BlockLabel(label: 'Recomendações'),
        const SizedBox(height: DelfosSpacing.xs),
        TemplateRecommendationHints(
          hints: TemplateRecommendationHints.forReport(
            description: definition.description,
            status: definition.status,
            sectionCount: definition.sectionCount,
            blockCount: definition.blockCount,
            hasQuery: hasQuery,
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
