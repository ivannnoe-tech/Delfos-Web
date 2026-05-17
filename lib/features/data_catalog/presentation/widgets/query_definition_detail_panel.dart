import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/certification_badge.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/ownership_badge.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/explainability/asset_explanation_text.dart';
import '../../../../shared/widgets/explainability/asset_relationship_chips.dart';
import '../../../../shared/widgets/explainability/asset_trust_checklist.dart';
import '../../../../shared/widgets/explainability/governance_status_help.dart';
import '../../../../shared/widgets/explainability/review_readiness_card.dart';
import '../../../../shared/widgets/explainability/semantic_risk_explanation.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../../templates/presentation/widgets/query_template_section.dart';
import '../../domain/query_definition.dart';
import 'query_definition_preview_section.dart';
import 'query_definition_readiness_sections.dart';

class QueryDefinitionDetailPanel extends ConsumerStatefulWidget {
  const QueryDefinitionDetailPanel({
    required this.definition,
    this.canMutate = false,
    this.mutationMessage,
    this.onEdit,
    this.onArchive,
    super.key,
  });

  final QueryDefinition definition;
  final bool canMutate;
  final String? mutationMessage;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  @override
  ConsumerState<QueryDefinitionDetailPanel> createState() =>
      _QueryDefinitionDetailPanelState();
}

class _QueryDefinitionDetailPanelState
    extends ConsumerState<QueryDefinitionDetailPanel> {
  bool _previewRequested = false;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: widget.definition.name,
      subtitle: widget.definition.queryKey,
      keyMono: widget.definition.queryKey,
      leadingIcon: Icons.terminal_outlined,
      leadingTone: typeTone(widget.definition.type),
      badges: [
        CatalogBadge(
          label: widget.definition.status,
          tone: statusTone(widget.definition.status),
        ),
        CatalogBadge(
          label: widget.definition.type,
          tone: typeTone(widget.definition.type),
        ),
        GovernanceStatusBadge(status: widget.definition.status, compact: true),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            CatalogDetailRow(
              label: 'Descrição',
              value: widget.definition.description,
            ),
            CatalogDetailRow(
              label: 'Dataset',
              value: widget.definition.datasetId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: widget.definition.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Limite padrão',
              value: widget.definition.defaultLimit?.toString(),
            ),
            CatalogDetailRow(
              label: 'Campo temporal',
              value: widget.definition.timeField,
            ),
            const CatalogDetailLabel(label: 'Granularidades'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: widget.definition.allowedGranularities),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: safeCatalogTags(widget.definition.tags)),
            CatalogDetailRow(
              label: 'Criado em',
              value: widget.definition.createdAt,
            ),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: widget.definition.updatedAt,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações declarativas',
          children: [
            Text(
              widget.mutationMessage ??
                  'Query declarativa. Execução real será fase futura.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (widget.canMutate) ...[
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.sm,
                runSpacing: DelfosSpacing.xs,
                children: [
                  DelfosButton(
                    label: 'Editar query',
                    icon: Icons.edit_outlined,
                    onPressed: widget.onEdit,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  DelfosButton(
                    label: 'Arquivar query',
                    icon: Icons.archive_outlined,
                    onPressed: widget.onArchive,
                    variant: DelfosButtonVariant.destructive,
                  ),
                ],
              ),
            ],
          ],
        ),
        CatalogDetailSection(
          title: 'Dataset',
          children: [
            QueryDefinitionDatasetBlock(definition: widget.definition),
          ],
        ),
        CatalogDetailSection(
          title: 'Prontidão declarativa',
          children: [
            QueryDefinitionReadinessBlock(definition: widget.definition),
          ],
        ),
        CatalogDetailSection(
          title: 'Governança Semântica',
          children: [
            Wrap(
              spacing: DelfosSpacing.xs,
              runSpacing: DelfosSpacing.xs,
              children: [
                GovernanceStatusBadge(status: widget.definition.status),
                const OwnershipBadge(ownerName: null),
                const CertificationBadge(isCertified: false),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticQualityIndicator(
              criteria: [
                QualityCriterion(
                  label: 'Nome definido',
                  met: widget.definition.name.isNotEmpty,
                ),
                QualityCriterion(
                  label: 'Descrição preenchida',
                  met: widget.definition.description != null &&
                      widget.definition.description!.isNotEmpty,
                ),
                QualityCriterion(
                  label: 'Status ativo',
                  met: widget.definition.status == 'active',
                ),
                QualityCriterion(
                  label: 'Métricas declaradas',
                  met: widget.definition.metricCount > 0,
                ),
                QualityCriterion(
                  label: 'Dimensões declaradas',
                  met: widget.definition.dimensionCount > 0,
                ),
                QualityCriterion(
                  label: 'Dataset vinculado',
                  met: widget.definition.datasetId.isNotEmpty,
                ),
                QualityCriterion(
                  label: 'Tags definidas',
                  met: widget.definition.tags.isNotEmpty,
                ),
              ],
              showChecklist: true,
            ),
            const SizedBox(height: DelfosSpacing.md),
            ...SemanticWarningCard.forEntity(
              description: widget.definition.description,
              status: widget.definition.status,
              tags: widget.definition.tags,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Explicabilidade',
          children: [
            AssetExplanationText(
              text: AssetExplanationText.forQuery(
                name: widget.definition.name,
                status: widget.definition.status,
                metricCount: widget.definition.metricCount,
                dimensionCount: widget.definition.dimensionCount,
                filterCount: widget.definition.filterCount,
                description: widget.definition.description,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            AssetRelationshipChips(
              dependsOn: [
                AssetRelationshipChips.datasetDep(widget.definition.datasetId),
              ],
              usedBy: [
                AssetRelationshipChips.dashboardUsage(0),
                AssetRelationshipChips.reportUsage(0),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            GovernanceStatusHelp(status: widget.definition.status),
            const SizedBox(height: DelfosSpacing.md),
            AssetTrustChecklist(
              assetName: widget.definition.name,
              criteria: AssetTrustChecklist.forQuery(
                description: widget.definition.description,
                status: widget.definition.status,
                metricCount: widget.definition.metricCount,
                dimensionCount: widget.definition.dimensionCount,
                datasetId: widget.definition.datasetId,
                tags: widget.definition.tags,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            ReviewReadinessCard(
              criteria: ReviewReadinessCard.forQuery(
                description: widget.definition.description,
                status: widget.definition.status,
                metricCount: widget.definition.metricCount,
                dimensionCount: widget.definition.dimensionCount,
                datasetId: widget.definition.datasetId,
                tags: widget.definition.tags,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticRiskExplanation(
              risks: SemanticRiskExplanation.forEntity(
                description: widget.definition.description,
                status: widget.definition.status,
                tags: widget.definition.tags,
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Templates',
          children: [
            QueryTemplateSection(definition: widget.definition),
          ],
        ),
        CatalogDetailSection(
          title: 'Métricas',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Field'),
                CatalogTableColumn('Aggregation'),
              ],
              rows: _safeRowsFromMaps(
                widget.definition.metrics,
                const ['key', 'label', 'field', 'aggregation'],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Dimensões',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Field'),
                CatalogTableColumn('Type'),
              ],
              rows: _safeRowsFromMaps(
                widget.definition.dimensions,
                const ['key', 'label', 'field', 'type'],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Filtros e ordenação',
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
                widget.definition.filters,
                const ['key', 'label', 'field', 'operator', 'required'],
              ),
            ),
            const SizedBox(height: 12),
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Field'),
                CatalogTableColumn('Direction'),
              ],
              rows: _safeRowsFromMaps(
                widget.definition.sorts,
                const ['field', 'direction'],
              ),
              emptyLabel: 'Nenhuma ordenação declarada.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata e settings',
          children: [
            const CatalogDetailLabel(label: 'Metadata'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(widget.definition.metadata),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(widget.definition.settings),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Query Preview Demo',
          children: [
            QueryDefinitionPreviewSection(
              definition: widget.definition,
              previewRequested: _previewRequested,
              onRequest: () => setState(() => _previewRequested = true),
            ),
          ],
        ),
      ],
    );
  }
}

List<List<String>> _safeRowsFromMaps(
  List<Map<String, Object?>> items,
  List<String> keys,
) {
  return [
    for (final item in items)
      [
        for (final key in keys)
          displayValue(sanitizeDeclarativeValue(item[key])),
      ],
  ];
}
