import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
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
      description: 'Dataset ${mapping.datasetKey}',
      isSelected: isSelected,
      onTap: onSelected,
      onTrailingAction: onSelected,
      trailingActionTooltip: 'Abrir detalhes',
      badges: [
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
      metrics: [
        CatalogMetric(label: 'Origem', value: mapping.safeSourcePath),
        CatalogMetric(label: 'Destino', value: mapping.safeTargetField),
        CatalogMetric(label: 'Transform', value: mapping.transform ?? '-'),
      ],
      tags: [
        if (mapping.connectionId != null) mapping.connectionId!,
        if (mapping.updatedAt != null) 'Atualizado ${mapping.updatedAt}',
      ],
    );
  }
}
