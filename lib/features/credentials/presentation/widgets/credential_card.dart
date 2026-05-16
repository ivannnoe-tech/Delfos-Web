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
      keyMono: 'ID ${credential.shortId}',
      leadingIcon: Icons.vpn_key_outlined,
      leadingTone: CatalogBadgeTone.info,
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
      metaItems: [
        CatalogMetaItem(
          label: credential.safeProvider,
          icon: Icons.dns_outlined,
        ),
        CatalogMetaItem(
          label: 'Preview ${credential.maskedPreview ?? '-'}',
          icon: Icons.visibility_off_outlined,
        ),
        CatalogMetaItem(
          label: credential.credentialRef,
          icon: Icons.link_outlined,
        ),
      ],
      tags: [
        if (credential.updatedAt != null) 'Atualizado ${credential.updatedAt}',
        if (credential.rotatedAt != null) 'Rotacionado ${credential.rotatedAt}',
      ],
    );
  }
}
