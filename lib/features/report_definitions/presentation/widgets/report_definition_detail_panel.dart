import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/certification_badge.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/ownership_badge.dart';
import '../../../../shared/widgets/semantic/semantic_lineage_view.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../../../shared/widgets/explainability/asset_explanation_text.dart';
import '../../../../shared/widgets/explainability/asset_relationship_chips.dart';
import '../../../../shared/widgets/explainability/asset_trust_checklist.dart';
import '../../../../shared/widgets/explainability/governance_status_help.dart';
import '../../../../shared/widgets/explainability/review_readiness_card.dart';
import '../../../../shared/widgets/explainability/semantic_risk_explanation.dart';
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../../templates/presentation/widgets/report_template_section.dart';
import '../../domain/report_definition.dart';

class ReportDefinitionDetailPanel extends StatelessWidget {
  const ReportDefinitionDetailPanel({
    required this.definition,
    required this.queries,
    required this.dashboards,
    this.canMutate = false,
    this.mutationMessage,
    this.onEdit,
    this.onArchive,
    super.key,
  });

  final ReportDefinition definition;
  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final bool canMutate;
  final String? mutationMessage;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  @override
  Widget build(BuildContext context) {
    final query = _findQuery(definition.queryDefinitionId);
    final dashboard = _findDashboard(definition.dashboardDefinitionId);

    return CatalogDetailPanel(
      title: definition.name,
      subtitle: definition.reportKey,
      keyMono: definition.reportKey,
      leadingIcon: Icons.description_outlined,
      leadingTone: typeTone(definition.visibility),
      badges: [
        CatalogBadge(
          label: definition.status,
          tone: statusTone(definition.status),
        ),
        CatalogBadge(
          label: definition.visibility,
          tone: typeTone(definition.visibility),
        ),
        GovernanceStatusBadge(status: definition.status, compact: true),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            const _FoundationNotice(),
            const SizedBox(height: DelfosSpacing.sm),
            CatalogDetailRow(
              label: 'Descrição',
              value: definition.description,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: definition.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Query definition',
              value: query == null
                  ? definition.queryDefinitionId
                  : '${query.name} (${query.queryKey})',
              monospace: query == null,
            ),
            CatalogDetailRow(
              label: 'Dataset resolvivel',
              value: query?.datasetId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Dashboard definition',
              value: dashboard == null
                  ? definition.dashboardDefinitionId
                  : '${dashboard.name} (${dashboard.dashboardKey})',
              monospace: dashboard == null,
            ),
            CatalogDetailRow(
              label: 'Criado em',
              value: definition.createdAt,
            ),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: definition.updatedAt,
            ),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: safeCatalogTags(definition.tags)),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações declarativas',
          children: [
            Text(
              mutationMessage ??
                  'Relatório declarativo. Exportação real será fase futura.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (canMutate) ...[
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.sm,
                runSpacing: DelfosSpacing.xs,
                children: [
                  DelfosButton(
                    label: 'Editar relatório',
                    icon: Icons.edit_outlined,
                    onPressed: onEdit,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  DelfosButton(
                    label: 'Arquivar relatório',
                    icon: Icons.archive_outlined,
                    onPressed: onArchive,
                    variant: DelfosButtonVariant.destructive,
                  ),
                ],
              ),
            ],
          ],
        ),
        CatalogDetailSection(
          title: 'Governança Semântica',
          children: [
            Wrap(
              spacing: DelfosSpacing.xs,
              runSpacing: DelfosSpacing.xs,
              children: [
                GovernanceStatusBadge(status: definition.status),
                const OwnershipBadge(ownerName: null),
                const CertificationBadge(isCertified: false),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticQualityIndicator(
              criteria: [
                QualityCriterion(
                  label: 'Nome definido',
                  met: definition.name.isNotEmpty,
                ),
                QualityCriterion(
                  label: 'Descrição preenchida',
                  met: definition.description != null &&
                      definition.description!.isNotEmpty,
                ),
                QualityCriterion(
                  label: 'Status ativo',
                  met: definition.status == 'active',
                ),
                QualityCriterion(
                  label: 'Seções declaradas',
                  met: definition.sectionCount > 0,
                ),
                QualityCriterion(
                  label: 'Blocos declarados',
                  met: definition.blockCount > 0,
                ),
                QualityCriterion(
                  label: 'Tags definidas',
                  met: definition.tags.isNotEmpty,
                ),
              ],
              showChecklist: true,
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticLineageView(
              steps: [
                LineageStep(
                  label: 'Query',
                  icon: Icons.query_stats,
                  isActive: definition.queryDefinitionId != null,
                  sublabel: definition.queryDefinitionId != null
                      ? 'Vinculada'
                      : 'Não vinculada',
                ),
                LineageStep(
                  label: 'Dashboard',
                  icon: Icons.dashboard,
                  isActive: definition.dashboardDefinitionId != null,
                  sublabel: definition.dashboardDefinitionId != null
                      ? 'Vinculado'
                      : 'Não vinculado',
                ),
                const LineageStep(
                  label: 'Relatório',
                  icon: Icons.description,
                  isActive: true,
                  sublabel: 'Este relatório',
                ),
              ],
              compact: true,
            ),
            const SizedBox(height: DelfosSpacing.md),
            ...SemanticWarningCard.forEntity(
              description: definition.description,
              status: definition.status,
              tags: definition.tags,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Explicabilidade',
          children: [
            AssetExplanationText(
              text: AssetExplanationText.forReport(
                name: definition.name,
                status: definition.status,
                blockCount: definition.blockCount,
                sectionCount: definition.sectionCount,
                queryName: query?.name,
                dashboardName: dashboard?.name,
                description: definition.description,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            AssetRelationshipChips(
              dependsOn: [
                AssetRelationshipChips.queryUsage(query != null ? 1 : 0),
                AssetRelationshipChips.dashboardUsage(
                  dashboard != null ? 1 : 0,
                ),
              ],
              usedBy: const [],
            ),
            const SizedBox(height: DelfosSpacing.md),
            GovernanceStatusHelp(status: definition.status),
            const SizedBox(height: DelfosSpacing.md),
            AssetTrustChecklist(
              assetName: definition.name,
              criteria: [
                TrustCriterion(
                  label: 'Descrição definida',
                  met: definition.description != null &&
                      definition.description!.isNotEmpty,
                ),
                TrustCriterion(
                  label: 'Status ativo',
                  met: definition.status == 'active',
                ),
                TrustCriterion(
                  label: 'Query vinculada',
                  met: definition.queryDefinitionId != null,
                ),
                TrustCriterion(
                  label: 'Seções declaradas',
                  met: definition.sectionCount > 0,
                ),
                TrustCriterion(
                  label: 'Blocos declarados',
                  met: definition.blockCount > 0,
                ),
                TrustCriterion(
                  label: 'Tags definidas',
                  met: definition.tags.isNotEmpty,
                ),
                TrustCriterion(
                  label: 'Não deprecado',
                  met: definition.status != 'deprecated' &&
                      definition.status != 'archived',
                ),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            ReviewReadinessCard(
              criteria: [
                ReadinessCriterion(
                  label: 'Descrição preenchida',
                  met: definition.description != null &&
                      definition.description!.isNotEmpty,
                  action: 'Adicione uma descrição',
                ),
                ReadinessCriterion(
                  label: 'Status definido',
                  met: definition.status != 'draft',
                  action: 'Altere o status',
                ),
                ReadinessCriterion(
                  label: 'Query vinculada',
                  met: definition.queryDefinitionId != null,
                  action: 'Vincule uma query',
                ),
                ReadinessCriterion(
                  label: 'Seções declaradas',
                  met: definition.sectionCount > 0,
                  action: 'Defina seções',
                ),
                ReadinessCriterion(
                  label: 'Blocos declarados',
                  met: definition.blockCount > 0,
                  action: 'Adicione blocos',
                ),
                ReadinessCriterion(
                  label: 'Tags definidas',
                  met: definition.tags.isNotEmpty,
                  action: 'Adicione tags',
                ),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticRiskExplanation(
              risks: SemanticRiskExplanation.forEntity(
                description: definition.description,
                status: definition.status,
                tags: definition.tags,
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Templates',
          children: [
            ReportTemplateSection(
              definition: definition,
              query: query,
              dashboard: dashboard,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Origem declarativa',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata({
                'queryDefinitionId': definition.queryDefinitionId,
                'query': query == null ? 'Não resolvida' : query.name,
                'datasetId': query?.datasetId ?? 'Não resolvido',
                'dashboardDefinitionId': definition.dashboardDefinitionId,
                'dashboard':
                    dashboard == null ? 'Não resolvido' : dashboard.name,
                'dashboardWidgets': dashboard?.widgetCount ?? 0,
                'runtime': 'Query real/runtime real serão fases futuras',
              }),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Layout',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.layout),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Seções',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Title'),
                CatalogTableColumn('Order'),
                CatalogTableColumn('Layout'),
              ],
              rows: _safeRowsFromMaps(
                definition.sections,
                const [
                  ['key', 'sectionKey', 'id'],
                  ['title'],
                  ['order'],
                  ['layout'],
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Blocos/widgets',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Title'),
                CatalogTableColumn('Type'),
                CatalogTableColumn('Section'),
                CatalogTableColumn('Query'),
              ],
              rows: _safeRowsFromMaps(
                definition.blocks,
                const [
                  ['key', 'blockKey', 'widgetKey', 'id'],
                  ['title'],
                  ['type'],
                  ['sectionKey'],
                  ['queryDefinitionId'],
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Filtros e parâmetros',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Field'),
                CatalogTableColumn('Operator'),
                CatalogTableColumn('Required'),
              ],
              rows: _safeRowsFromMaps(
                definition.filters,
                const [
                  ['key', 'filterKey', 'id'],
                  ['label'],
                  ['field'],
                  ['operator'],
                  ['required'],
                ],
              ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Type'),
                CatalogTableColumn('Required'),
              ],
              rows: _safeRowsFromMaps(
                definition.parameters,
                const [
                  ['key', 'parameterKey', 'id'],
                  ['label'],
                  ['type'],
                  ['required'],
                ],
              ),
              emptyLabel: 'Nenhum parâmetro declarado.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Exportação declarativa',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.exportOptions),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'PDF/Excel/CSV ainda não são gerados.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata e settings',
          children: [
            const CatalogDetailLabel(label: 'Metadata'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.metadata),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.settings),
            ),
          ],
        ),
      ],
    );
  }

  QueryDefinition? _findQuery(String? id) {
    final normalized = id?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    for (final query in queries) {
      if (query.id == normalized) {
        return query;
      }
    }
    return null;
  }

  DashboardDefinition? _findDashboard(String? id) {
    final normalized = id?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    for (final dashboard in dashboards) {
      if (dashboard.id == normalized) {
        return dashboard;
      }
    }
    return null;
  }
}

class _FoundationNotice extends StatelessWidget {
  const _FoundationNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Text(
          'Relatório declarativo. Exportação real será fase futura. PDF/Excel/CSV ainda não são gerados. Query real/runtime real serão fases futuras.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

List<List<String>> _safeRowsFromMaps(
  List<Map<String, Object?>> items,
  List<List<String>> keyGroups,
) {
  return [
    for (final item in items)
      [
        for (final keys in keyGroups)
          displayValue(_readFirstSafeValue(item, keys)),
      ],
  ];
}

Object? _readFirstSafeValue(Map<String, Object?> item, List<String> keys) {
  final sanitized = sanitizeDeclarativeMetadata(item);
  for (final key in keys) {
    final value = sanitized[key];
    if (value != null) {
      return value;
    }
  }
  return null;
}
