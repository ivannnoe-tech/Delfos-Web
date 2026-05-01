import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/credential.dart';

class CredentialCard extends StatelessWidget {
  const CredentialCard({
    required this.credential,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final Credential credential;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return CatalogEntityCard(
      title: credential.name,
      subtitle: 'ID ${credential.shortId}',
      isSelected: isSelected,
      onTap: onSelected,
      onTrailingAction: onSelected,
      trailingActionTooltip: 'Abrir detalhes',
      badges: [
        CatalogBadge(
          label: credential.status,
          tone: statusTone(credential.status),
        ),
        CatalogBadge(
          label: credential.type,
          tone: typeTone(credential.type),
        ),
        const CatalogBadge(
          label: 'valor protegido',
          tone: CatalogBadgeTone.info,
          icon: Icons.key_outlined,
        ),
      ],
      metrics: [
        CatalogMetric(label: 'Provider', value: credential.safeProvider),
        CatalogMetric(
          label: 'Preview',
          value: credential.maskedPreview ?? '-',
        ),
        CatalogMetric(label: 'Ref', value: credential.credentialRef),
      ],
      tags: [
        if (credential.updatedAt != null) 'Atualizado ${credential.updatedAt}',
        if (credential.rotatedAt != null) 'Rotacionado ${credential.rotatedAt}',
      ],
    );
  }
}
