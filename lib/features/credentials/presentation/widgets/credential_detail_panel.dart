import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/credential.dart';

class CredentialDetailPanel extends StatelessWidget {
  const CredentialDetailPanel({
    required this.credential,
    required this.canMutate,
    required this.mutationMessage,
    required this.onRotate,
    required this.onRevoke,
    super.key,
  });

  final Credential credential;
  final bool canMutate;
  final String mutationMessage;
  final VoidCallback onRotate;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: credential.name,
      subtitle: 'ID ${credential.shortId}',
      keyMono: 'ID ${credential.shortId}',
      leadingIcon: Icons.vpn_key_outlined,
      leadingTone: CatalogBadgeTone.info,
      badges: [
        CatalogBadge(
          label: credential.status,
          tone: statusTone(credential.status),
        ),
        CatalogBadge(
          label: credential.type,
          tone: typeTone(credential.type),
        ),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo seguro',
          children: [
            const _CredentialNotice(),
            const SizedBox(height: DelfosSpacing.md),
            CatalogDetailRow(label: 'Nome', value: credential.name),
            CatalogDetailRow(label: 'Provider', value: credential.safeProvider),
            CatalogDetailRow(label: 'Tipo', value: credential.type),
            CatalogDetailRow(label: 'Status', value: credential.status),
            CatalogDetailRow(
              label: 'Masked preview',
              value: credential.maskedPreview,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Segredo protegido',
              value: credential.hasProtectedSecret ? 'Sim' : 'Não informado',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Referências',
          children: [
            CatalogDetailRow(
              label: 'credentialRef',
              value: credential.credentialRef,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Connection ID',
              value: credential.connectionId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: credential.tenantId,
              monospace: true,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações sensíveis',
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
                    label: 'Rotacionar',
                    icon: Icons.sync_lock_outlined,
                    onPressed: onRotate,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  if (credential.canRevoke)
                    DelfosButton(
                      label: 'Revogar',
                      icon: Icons.block_outlined,
                      onPressed: onRevoke,
                      variant: DelfosButtonVariant.destructive,
                    ),
                ],
              ),
            ],
          ],
        ),
        CatalogDetailSection(
          title: 'Auditoria foundation',
          children: [
            CatalogDetailRow(label: 'Criado em', value: credential.createdAt),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: credential.updatedAt,
            ),
            CatalogDetailRow(
              label: 'Rotacionado em',
              value: credential.rotatedAt,
            ),
            CatalogDetailRow(label: 'Revogado em', value: credential.revokedAt),
            CatalogDetailRow(label: 'Criado por', value: credential.createdBy),
            CatalogDetailRow(
              label: 'Atualizado por',
              value: credential.updatedBy,
            ),
            CatalogDetailRow(
              label: 'ID completo',
              value: credential.id,
              monospace: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _CredentialNotice extends StatelessWidget {
  const _CredentialNotice();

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
        'Credencial protegida não significa conexão testada. Esta tela não '
        'executa chamada externa real, discovery, sync, conector real ou local '
        'agent. Segredos reais nunca são retornados pela API nem renderizados.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
      ),
    );
  }
}
