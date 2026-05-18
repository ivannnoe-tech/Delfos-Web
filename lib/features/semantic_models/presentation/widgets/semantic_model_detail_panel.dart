import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/certification_badge.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/ownership_badge.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../domain/semantic_model.dart';

/// Declarative detail panel for a semantic model. Metadata-only — it renders
/// the declared measures, dimensions and glossary; it never executes them.
class SemanticModelDetailPanel extends StatelessWidget {
  const SemanticModelDetailPanel({
    required this.model,
    this.canMutate = false,
    this.mutationMessage,
    this.onEdit,
    this.onArchive,
    super.key,
  });

  final SemanticModel model;
  final bool canMutate;
  final String? mutationMessage;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  @override
  Widget build(BuildContext context) {
    final hasDescription =
        model.description != null && model.description!.isNotEmpty;

    return CatalogDetailPanel(
      title: model.name,
      subtitle: model.modelKey,
      keyMono: model.modelKey,
      leadingIcon: Icons.schema_outlined,
      leadingTone: statusTone(model.status),
      badges: [
        CatalogBadge(label: model.status, tone: statusTone(model.status)),
        GovernanceStatusBadge(status: model.status, compact: true),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            CatalogDetailRow(label: 'Descrição', value: model.description),
            CatalogDetailRow(
              label: 'Tenant',
              value: model.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(label: 'Owner', value: model.owner),
            CatalogDetailRow(label: 'Steward', value: model.steward),
            CatalogDetailRow(
              label: 'Certification owner',
              value: model.certificationOwner,
            ),
            CatalogDetailRow(label: 'Criado em', value: model.createdAt),
            CatalogDetailRow(label: 'Atualizado em', value: model.updatedAt),
            const CatalogDetailLabel(label: 'Datasets relacionados'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: model.datasetKeys),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: safeCatalogTags(model.tags)),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações declarativas',
          children: [
            Text(
              mutationMessage ??
                  'Modelo semântico declarativo. Semantic engine, SQL e '
                      'execução real pertencem a fases futuras.',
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
                    label: 'Editar modelo',
                    icon: Icons.edit_outlined,
                    onPressed: onEdit,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  DelfosButton(
                    label: 'Arquivar modelo',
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
                GovernanceStatusBadge(status: model.status),
                OwnershipBadge(ownerName: model.owner),
                CertificationBadge(isCertified: model.status == 'certified'),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            SemanticQualityIndicator(
              criteria: [
                QualityCriterion(
                  label: 'Nome definido',
                  met: model.name.isNotEmpty,
                ),
                QualityCriterion(
                  label: 'Descrição preenchida',
                  met: hasDescription,
                ),
                QualityCriterion(
                  label: 'Owner definido',
                  met: model.owner != null,
                ),
                QualityCriterion(
                  label: 'Measures declaradas',
                  met: model.measureCount > 0,
                ),
                QualityCriterion(
                  label: 'Dimensions declaradas',
                  met: model.dimensionCount > 0,
                ),
                QualityCriterion(
                  label: 'Tags definidas',
                  met: model.tags.isNotEmpty,
                ),
              ],
              showChecklist: true,
            ),
            const SizedBox(height: DelfosSpacing.md),
            ...SemanticWarningCard.forEntity(
              description: model.description,
              owner: model.owner,
              status: model.status,
              tags: model.tags,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Measures',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Name'),
                CatalogTableColumn('Aggregation'),
                CatalogTableColumn('Semantic type'),
                CatalogTableColumn('Status'),
              ],
              rows: _safeRowsFromMaps(
                model.measures,
                const [
                  ['key'],
                  ['name'],
                  ['aggregation'],
                  ['semanticType'],
                  ['status'],
                ],
              ),
              emptyLabel: 'Nenhuma measure declarada.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Dimensions',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Name'),
                CatalogTableColumn('Domain'),
                CatalogTableColumn('Semantic type'),
                CatalogTableColumn('Status'),
              ],
              rows: _safeRowsFromMaps(
                model.dimensions,
                const [
                  ['key'],
                  ['name'],
                  ['domain'],
                  ['semanticType'],
                  ['status'],
                ],
              ),
              emptyLabel: 'Nenhuma dimension declarada.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Glossário',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Name'),
                CatalogTableColumn('Domain'),
                CatalogTableColumn('Status'),
              ],
              rows: _safeRowsFromMaps(
                model.glossaryTerms,
                const [
                  ['key'],
                  ['name'],
                  ['domain'],
                  ['status'],
                ],
              ),
              emptyLabel: 'Nenhum termo de glossário declarado.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Qualidade declarada',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(model.quality),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata e settings',
          children: [
            const CatalogDetailLabel(label: 'Metadata'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(model.metadata),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(model.settings),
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
