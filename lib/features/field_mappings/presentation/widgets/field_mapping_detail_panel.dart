import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/semantic_type_badge.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../../../shared/widgets/explainability/asset_explanation_text.dart';
import '../../../../shared/widgets/explainability/asset_relationship_chips.dart';
import '../../../../shared/widgets/explainability/governance_status_help.dart';
import '../../../../shared/widgets/explainability/semantic_risk_explanation.dart';
import '../../domain/field_mapping.dart';

class FieldMappingDetailPanel extends StatelessWidget {
  const FieldMappingDetailPanel({
    required this.mapping,
    required this.canMutate,
    required this.mutationMessage,
    required this.onEdit,
    required this.onDeactivate,
    super.key,
  });

  final FieldMapping mapping;
  final bool canMutate;
  final String mutationMessage;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: mapping.safeTargetField,
      subtitle: 'ID ${mapping.shortId}',
      keyMono: 'dataset ${mapping.datasetKey}',
      leadingIcon: Icons.swap_horiz_outlined,
      leadingTone: typeTone(mapping.targetType),
      badges: [
        CatalogBadge(
          label: mapping.status,
          tone: statusTone(mapping.status),
        ),
        CatalogBadge(
          label: mapping.targetType,
          tone: typeTone(mapping.targetType),
        ),
        GovernanceStatusBadge(status: mapping.status, compact: true),
        SemanticTypeBadge(semanticType: mapping.targetType, compact: true),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo seguro',
          children: [
            const _MappingNotice(),
            const SizedBox(height: DelfosSpacing.md),
            CatalogDetailRow(label: 'Dataset', value: mapping.datasetKey),
            CatalogDetailRow(
              label: 'Origem',
              value: mapping.safeSourcePath,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Destino',
              value: mapping.safeTargetField,
              monospace: true,
            ),
            CatalogDetailRow(label: 'Tipo destino', value: mapping.targetType),
            CatalogDetailRow(
              label: 'Obrigatorio',
              value: mapping.required ? 'Sim' : 'Não',
            ),
            CatalogDetailRow(label: 'Transform', value: mapping.transform),
            CatalogDetailRow(label: 'Status', value: mapping.status),
          ],
        ),
        CatalogDetailSection(
          title: 'Referências',
          children: [
            CatalogDetailRow(
              label: 'Connection ID',
              value: mapping.connectionId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: mapping.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'ID completo',
              value: mapping.id,
              monospace: true,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações',
          children: [
            Text(
              mutationMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (canMutate) ...[
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.sm,
                runSpacing: DelfosSpacing.sm,
                children: [
                  DelfosButton(
                    label: 'Editar',
                    icon: Icons.edit_outlined,
                    onPressed: onEdit,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  if (mapping.canDeactivate)
                    DelfosButton(
                      label: 'Desativar',
                      icon: Icons.block_outlined,
                      onPressed: onDeactivate,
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
                GovernanceStatusBadge(status: mapping.status),
                SemanticTypeBadge(semanticType: mapping.targetType),
              ],
            ),
            const SizedBox(height: DelfosSpacing.md),
            ...SemanticWarningCard.forEntity(
              status: mapping.status,
              tags: const [],
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Explicabilidade',
          children: [
            AssetExplanationText(
              text: '${mapping.safeTargetField} é um mapeamento de campo ${mapping.status == 'active' ? 'ativo' : 'inativo'} do dataset ${mapping.datasetKey}. Tipo destino: ${mapping.targetType}.${mapping.transform != null ? ' Transform: ${mapping.transform}.' : ''}',
            ),
            const SizedBox(height: DelfosSpacing.md),
            AssetRelationshipChips(
              dependsOn: [
                AssetRelationshipChips.datasetDep(mapping.datasetKey),
                AssetRelationshipChips.connectionDep(mapping.connectionId),
              ],
              usedBy: const [],
            ),
            const SizedBox(height: DelfosSpacing.md),
            GovernanceStatusHelp(status: mapping.status),
            const SizedBox(height: DelfosSpacing.md),
            SemanticRiskExplanation(
              risks: SemanticRiskExplanation.forEntity(
                status: mapping.status,
                tags: const [],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Auditoria foundation',
          children: [
            CatalogDetailRow(label: 'Criado em', value: mapping.createdAt),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: mapping.updatedAt,
            ),
          ],
        ),
      ],
    );
  }
}

class _MappingNotice extends StatelessWidget {
  const _MappingNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Text(
        'Mapeamento declarativo. Discovery real de schema, validação real de dados '
        'e execução por conectores serão fases futuras.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
      ),
    );
  }
}
