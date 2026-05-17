import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../domain/field_mapping.dart';

class FieldMappingCard extends StatelessWidget {
  const FieldMappingCard({
    required this.mapping,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final FieldMapping mapping;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return CatalogEntityCard(
      title: '${mapping.safeSourcePath} -> ${mapping.safeTargetField}',
      subtitle: 'ID ${mapping.shortId}',
      keyMono: 'dataset ${mapping.datasetKey}',
      leadingIcon: Icons.swap_horiz_outlined,
      leadingTone: typeTone(mapping.targetType),
      isSelected: isSelected,
      onTap: onSelected,
      onTrailingAction: onSelected,
      trailingActionTooltip: 'Abrir detalhes',
      badges: [
        GovernanceStatusBadge(status: mapping.status, compact: true),
        CatalogBadge(
          label: mapping.status,
          tone: statusTone(mapping.status),
        ),
        CatalogBadge(
          label: mapping.targetType,
          tone: typeTone(mapping.targetType),
        ),
        if (mapping.required)
          const CatalogBadge(
            label: 'required',
            tone: CatalogBadgeTone.warning,
            icon: Icons.priority_high_outlined,
          ),
      ],
      metaItems: [
        CatalogMetaItem(
          label: mapping.safeSourcePath,
          icon: Icons.input_outlined,
        ),
        CatalogMetaItem(
          label: mapping.safeTargetField,
          icon: Icons.adjust_outlined,
        ),
        CatalogMetaItem(
          label: mapping.transform ?? 'sem transform',
          icon: Icons.transform_outlined,
        ),
      ],
      tags: [
        if (mapping.connectionId != null) mapping.connectionId!,
        if (mapping.updatedAt != null) 'Atualizado ${mapping.updatedAt}',
      ],
    );
  }
}
