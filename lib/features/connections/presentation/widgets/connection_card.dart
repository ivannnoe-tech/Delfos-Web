import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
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
      keyMono: 'ID ${connection.shortId}',
      description: connection.description,
      leadingIcon: Icons.hub_outlined,
      leadingTone: typeTone(connection.type),
      isSelected: isSelected,
      onTap: onSelected,
      onTrailingAction: onSelected,
      trailingActionTooltip: 'Abrir detalhes',
      badges: [
        GovernanceStatusBadge(status: connection.status, compact: true),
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
      metaItems: [
        CatalogMetaItem(
          label: connection.provider,
          icon: Icons.dns_outlined,
        ),
        CatalogMetaItem(
          label: connection.sourceType,
          icon: Icons.cable_outlined,
        ),
        CatalogMetaItem(
          label: connection.authType,
          icon: Icons.lock_outline,
        ),
      ],
      tags: [
        if (connection.environment != null) connection.environment!,
        if (connection.updatedAt != null) 'Atualizado ${connection.updatedAt}',
      ],
    );
  }
}
