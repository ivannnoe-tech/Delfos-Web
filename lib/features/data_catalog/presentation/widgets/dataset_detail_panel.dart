import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/certification_badge.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/ownership_badge.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_type_badge.dart';
import '../../../../shared/widgets/explainability/asset_explanation_text.dart';
import '../../../../shared/widgets/explainability/asset_relationship_chips.dart';
import '../../../../shared/widgets/explainability/asset_trust_checklist.dart';
import '../../../../shared/widgets/explainability/governance_status_help.dart';
import '../../../../shared/widgets/explainability/review_readiness_card.dart';
import '../../../../shared/widgets/explainability/semantic_risk_explanation.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../domain/dataset.dart';
import 'dataset_field_mappings_section.dart';

class DatasetDetailPanel extends StatelessWidget {
  const DatasetDetailPanel({required this.dataset, super.key});

  final Dataset dataset;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: dataset.name,
      subtitle: dataset.datasetKey,
      keyMono: dataset.datasetKey,
      leadingIcon: Icons.storage_outlined,
      leadingTone: typeTone(dataset.sourceType),
      badges: [
        CatalogBadge(label: dataset.status, tone: statusTone(dataset.status)),
        CatalogBadge(
          label: dataset.sourceType,
          tone: typeTone(dataset.sourceType),
        ),
        CatalogBadge(
          label: dataset.schemaMode,
          tone: typeTone(dataset.schemaMode),
        ),
        GovernanceStatusBadge(status: dataset.status, compact: true),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            CatalogDetailRow(label: 'Descricao', value: dataset.description),
            CatalogDetailRow(
              label: 'Tenant',
              value: dataset.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Connection',
              value: dataset.connectionId,
              monospace: true,
            ),
            CatalogDetailRow(label: 'Refresh', value: dataset.refreshMode),
            CatalogDetailRow(label: 'Campo temporal', value: dataset.timeField),
            CatalogDetailRow(label: 'Criado em', value: dataset.createdAt),
            CatalogDetailRow(label: 'Atualizado em', value: dataset.updatedAt),
          ],
        ),
        CatalogDetailSection(
          title: 'Chaves e tags',
          children: [
            CatalogDetailRow(label: 'ID', value: dataset.id, monospace: true),
            CatalogDetailRow(label: 'Dataset key', value: dataset.datasetKey),
            const CatalogDetailLabel(label: 'Primary keys'),
            const SizedBox(height: 4),
            CatalogDetailChips(
              values: safeCatalogTags(dataset.primaryKeyFields),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: safeCatalogTags(dataset.tags)),
          ],
        ),
        CatalogDetailSection(
          title: 'Fields',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Type'),
                CatalogTableColumn('Semantic Role'),
                CatalogTableColumn('Required'),
              ],
              rows: _safeRowsFromMaps(
                dataset.fields,
                const ['key', 'label', 'type', 'semanticRole', 'required'],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Mapeamentos / De-Para',
          children: [
            DatasetFieldMappingsSection(dataset: dataset),
          ],
        ),
        CatalogDetailSection(
          title: 'Governanca Semantica',
          children: [
            Wrap(
              spacing: DelfosSpacing.xs,
              runSpacing: DelfosSpacing.xs,
              children: [
                GovernanceStatusBadge(status: dataset.status),
                const OwnershipBadge(ownerName: null),
                const CertificationBadge(isCertified: false),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticQualityIndicator(
              criteria: SemanticQualityIndicator.forDataset(
                name: dataset.name,
                description: dataset.description,
                status: dataset.status,
                fieldCount: dataset.fieldCount,
                tags: dataset.tags,
              ),
              showChecklist: true,
            ),
            const SizedBox(height: DelfosSpacing.md),
            if (_extractSemanticTypes(dataset.fields).isNotEmpty) ...[
              const CatalogDetailLabel(label: 'Tipos semanticos encontrados'),
              const SizedBox(height: 4),
              Wrap(
                spacing: DelfosSpacing.xxs,
                runSpacing: DelfosSpacing.xxs,
                children: [
                  for (final type in _extractSemanticTypes(dataset.fields))
                    SemanticTypeBadge(semanticType: type, compact: true),
                ],
              ),
              const SizedBox(height: DelfosSpacing.md),
            ],
            ..._buildSemanticWarnings(dataset),
          ],
        ),
        CatalogDetailSection(
          title: 'Explicabilidade',
          children: [
            AssetExplanationText(
              text: AssetExplanationText.forDataset(
                name: dataset.name,
                status: dataset.status,
                fieldCount: dataset.fieldCount,
                tags: dataset.tags,
                description: dataset.description,
                sourceType: dataset.sourceType,
                connectionId: dataset.connectionId,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            AssetRelationshipChips(
              dependsOn: [
                AssetRelationshipChips.connectionDep(dataset.connectionId),
              ],
              usedBy: [
                AssetRelationshipChips.fieldMappingUsage(0),
                AssetRelationshipChips.queryUsage(0),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            GovernanceStatusHelp(status: dataset.status),
            const SizedBox(height: DelfosSpacing.md),
            AssetTrustChecklist(
              assetName: dataset.name,
              criteria: AssetTrustChecklist.forDataset(
                description: dataset.description,
                status: dataset.status,
                fieldCount: dataset.fieldCount,
                tags: dataset.tags,
                connectionId: dataset.connectionId,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            ReviewReadinessCard(
              criteria: ReviewReadinessCard.forDataset(
                description: dataset.description,
                status: dataset.status,
                fieldCount: dataset.fieldCount,
                tags: dataset.tags,
                connectionId: dataset.connectionId,
              ),
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticRiskExplanation(
              risks: SemanticRiskExplanation.forEntity(
                description: dataset.description,
                status: dataset.status,
                tags: dataset.tags,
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
              values: sanitizeDeclarativeMetadata(dataset.metadata),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(dataset.settings),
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

List<String> _extractSemanticTypes(List<Map<String, Object?>> fields) {
  final types = <String>{};
  for (final field in fields) {
    final type = field['type'];
    if (type is String && type.isNotEmpty && type != 'unknown') {
      types.add(type);
    }
  }
  return types.toList()..sort();
}

List<Widget> _buildSemanticWarnings(Dataset dataset) {
  return SemanticWarningCard.forEntity(
    description: dataset.description,
    status: dataset.status,
    tags: dataset.tags,
  );
}
