import 'package:flutter/material.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/ownership_badge.dart';
import '../../../../shared/widgets/semantic/certification_badge.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../../../shared/widgets/explainability/asset_explanation_text.dart';
import '../../../../shared/widgets/explainability/asset_relationship_chips.dart';
import '../../../../shared/widgets/explainability/asset_trust_checklist.dart';
import '../../../../shared/widgets/explainability/governance_status_help.dart';
import '../../../../shared/widgets/explainability/review_readiness_card.dart';
import '../../../../shared/widgets/explainability/semantic_risk_explanation.dart';
import '../../../templates/presentation/widgets/dashboard_template_section.dart';
import '../../domain/dashboard_definition.dart';
import 'dashboard_definition_readiness_sections.dart';
import 'dashboard_preview_demo_panel.dart';

class DashboardDefinitionDetailPanel extends StatelessWidget {
  const DashboardDefinitionDetailPanel({
    required this.definition,
    this.canMutate = false,
    this.mutationMessage,
    this.onEdit,
    this.onArchive,
    super.key,
  });

  final DashboardDefinition definition;
  final bool canMutate;
  final String? mutationMessage;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: definition.name,
      subtitle: definition.dashboardKey,
      keyMono: definition.dashboardKey,
      leadingIcon: Icons.dashboard_outlined,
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
          title: 'Preview Demo',
          children: [
            DashboardPreviewDemoPanel(
              definition: definition,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações declarativas',
          children: [
            Text(
              mutationMessage ??
                  'Dashboard declarativo. Edição e runtime final pertencem a fases futuras.',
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
                    label: 'Editar dashboard',
                    icon: Icons.edit_outlined,
                    onPressed: onEdit,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  DelfosButton(
                    label: 'Arquivar dashboard',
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
          title: 'Queries / Prontidão',
          children: [
            DashboardDefinitionReadinessBlock(definition: definition),
          ],
        ),
        CatalogDetailSection(
          title: 'Resumo',
          children: [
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
                  label: 'Widgets declarados',
                  met: definition.widgetCount > 0,
                ),
                QualityCriterion(
                  label: 'Seções definidas',
                  met: definition.sectionCount > 0,
                ),
                QualityCriterion(
                  label: 'Tags definidas',
                  met: definition.tags.isNotEmpty,
                ),
              ],
              showChecklist: true,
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
              text: AssetExplanationText.forDashboard(
                name: definition.name,
                status: definition.status,
                widgetCount: definition.widgetCount,
                sectionCount: definition.sectionCount,
                description: definition.description,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            AssetRelationshipChips(
              dependsOn: [
                AssetRelationshipChips.queryUsage(definition.widgetCount),
              ],
              usedBy: [
                AssetRelationshipChips.reportUsage(0),
              ],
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
                  label: 'Widgets declarados',
                  met: definition.widgetCount > 0,
                ),
                TrustCriterion(
                  label: 'Seções definidas',
                  met: definition.sectionCount > 0,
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
                  label: 'Widgets declarados',
                  met: definition.widgetCount > 0,
                  action: 'Adicione widgets',
                ),
                ReadinessCriterion(
                  label: 'Seções definidas',
                  met: definition.sectionCount > 0,
                  action: 'Defina seções',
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
            DashboardTemplateSection(definition: definition),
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
                  ['sectionKey', 'key', 'id'],
                  ['title'],
                  ['order'],
                  ['layout'],
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Widgets',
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
                definition.widgets,
                const [
                  ['widgetKey', 'key', 'id'],
                  ['title'],
                  ['type'],
                  ['sectionKey', 'sectionId'],
                  ['queryDefinitionId'],
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Filtros',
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
                  ['filterKey', 'key', 'id'],
                  ['label'],
                  ['field'],
                  ['operator'],
                  ['required'],
                ],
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
