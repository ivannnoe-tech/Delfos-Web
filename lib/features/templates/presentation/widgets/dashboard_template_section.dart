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
import 'template_section_badges.dart';

/// Composes the declarative "Templates" content for a dashboard definition.
///
/// Metadata-only — no template engine, no duplication, no marketplace.
class DashboardTemplateSection extends StatelessWidget {
  const DashboardTemplateSection({required this.definition, super.key});

  final DashboardDefinition definition;

  List<String> _queryIds() {
    final ids = <String>{};
    for (final widget in definition.widgets) {
      final raw = widget['queryDefinitionId'];
      if (raw is String && raw.trim().isNotEmpty) ids.add(raw.trim());
    }
    return ids.toList();
  }

  @override
  Widget build(BuildContext context) {
    final criteria = TemplateReadinessCard.forDashboard(
      name: definition.name,
      description: definition.description,
      status: definition.status,
      widgetCount: definition.widgetCount,
      sectionCount: definition.sectionCount,
      filterCount: definition.filterCount,
      tags: definition.tags,
    );
    final level = TemplateReadinessCard.computeLevel(criteria);
    final domain = TemplateDomainChip.suggestDomain(
      name: definition.name,
      description: definition.description,
      tags: definition.tags,
    );
    final queryIds = _queryIds();
    final badges = templateBadgesFor(
      level: level,
      domain: domain,
      status: definition.status,
      requiresMapping: queryIds.isEmpty && definition.widgetCount > 0,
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
        TemplateReadinessCard(criteria: criteria, assetLabel: 'dashboard'),
        const SizedBox(height: DelfosSpacing.md),
        TemplatePreviewCard(
          title: 'Preview como template',
          domainLabel: TemplateDomainChip.labelFor(domain),
          items: [
            TemplatePreviewItem(
              label: 'Widgets',
              value: '${definition.widgetCount}',
              icon: Icons.widgets_outlined,
            ),
            TemplatePreviewItem(
              label: 'Seções',
              value: '${definition.sectionCount}',
              icon: Icons.dashboard_outlined,
            ),
            TemplatePreviewItem(
              label: 'Filtros declarativos',
              value: '${definition.filterCount}',
              icon: Icons.filter_alt_outlined,
            ),
            TemplatePreviewItem(
              label: 'Queries usadas',
              value: '${queryIds.length}',
              icon: Icons.query_stats_outlined,
            ),
          ],
          warnings: [
            if (definition.widgetCount == 0)
              'Sem widgets declarados — estrutura incompleta para template.',
            if (definition.status == 'draft')
              'Dashboard em draft — não verificado para reutilização.',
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
                kind: ReusableBlockKind.dashboardSection,
                count: definition.sectionCount,
              ),
            if (definition.widgetCount > 0)
              ReusableBlockChip(
                kind: ReusableBlockKind.kpi,
                count: definition.widgetCount,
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
              label: 'Query definitions',
              value: queryIds.isEmpty
                  ? 'Nenhuma referência declarada'
                  : '${queryIds.length} referência(s)',
              satisfied: queryIds.isNotEmpty || definition.widgetCount == 0,
            ),
            TemplateDependency(
              kind: TemplateDependencyKind.variable,
              label: 'Filtros declarativos',
              value: '${definition.filterCount} filtro(s)',
            ),
          ],
          warnings: [
            if (queryIds.isEmpty && definition.widgetCount > 0)
              'Widgets sem query vinculada exigem mapeamento antes da reutilização.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        SafeDuplicateHint(
          includes: const [
            'Estrutura de seções e widgets',
            'Filtros declarativos',
            'Layout declarativo',
          ],
          excludes: const [
            'Identificadores e tenant',
            'Responsável e auditoria',
            'Runtime e dados reais',
          ],
          dependencies: [
            if (queryIds.isNotEmpty) '${queryIds.length} query definition(s)',
          ],
          warnings: [
            if (definition.status == 'draft')
              'Saia de draft antes de usar como base.',
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        const _BlockLabel(label: 'Recomendações'),
        const SizedBox(height: DelfosSpacing.xs),
        TemplateRecommendationHints(
          hints: TemplateRecommendationHints.forDashboard(
            description: definition.description,
            status: definition.status,
            widgetCount: definition.widgetCount,
            sectionCount: definition.sectionCount,
            filterCount: definition.filterCount,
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
