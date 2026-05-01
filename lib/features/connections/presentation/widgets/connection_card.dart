import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/connection.dart';

class ConnectionCard extends StatelessWidget {
  const ConnectionCard({
    required this.connection,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final Connection connection;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return CatalogEntityCard(
      title: connection.name,
      subtitle: 'ID ${connection.shortId}',
      description: connection.description,
      isSelected: isSelected,
      onTap: onSelected,
      onTrailingAction: onSelected,
      trailingActionTooltip: 'Abrir detalhes',
      badges: [
        CatalogBadge(
          label: connection.status,
          tone: statusTone(connection.status),
        ),
        CatalogBadge(
          label: connection.type,
          tone: typeTone(connection.type),
        ),
        if (connection.hasCredentialReference)
          const CatalogBadge(
            label: 'credentialRef',
            tone: CatalogBadgeTone.info,
            icon: Icons.key_outlined,
          ),
      ],
      metrics: [
        CatalogMetric(label: 'Provider', value: connection.provider),
        CatalogMetric(label: 'Source', value: connection.sourceType),
        CatalogMetric(label: 'Auth', value: connection.authType),
      ],
      tags: [
        if (connection.environment != null) connection.environment!,
        if (connection.updatedAt != null) 'Atualizado ${connection.updatedAt}',
      ],
    );
  }
}
