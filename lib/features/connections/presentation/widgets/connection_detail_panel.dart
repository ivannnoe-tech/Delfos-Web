import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../credentials/domain/credential.dart';
import '../../domain/connection.dart';
import 'connection_credential_section.dart';

class ConnectionDetailPanel extends StatelessWidget {
  const ConnectionDetailPanel({
    required this.connection,
    required this.onEdit,
    required this.credentials,
    required this.canMutateCredentialAssociation,
    required this.associationContractSupported,
    required this.credentialAssociationMessage,
    required this.canMutateConnection,
    required this.connectionMutationMessage,
    required this.onRetryCredentials,
    required this.onAssociateCredential,
    required this.onRemoveCredentialAssociation,
    super.key,
  });

  final Connection connection;
  final VoidCallback onEdit;
  final AsyncValue<List<Credential>> credentials;
  final bool canMutateCredentialAssociation;
  final bool associationContractSupported;
  final String credentialAssociationMessage;
  final bool canMutateConnection;
  final String connectionMutationMessage;
  final VoidCallback onRetryCredentials;
  final VoidCallback onAssociateCredential;
  final VoidCallback onRemoveCredentialAssociation;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: connection.name,
      subtitle: 'ID ${connection.shortId}',
      keyMono: 'ID ${connection.shortId}',
      leadingIcon: Icons.hub_outlined,
      leadingTone: typeTone(connection.type),
      badges: [
        CatalogBadge(
          label: connection.status,
          tone: statusTone(connection.status),
        ),
        CatalogBadge(
          label: connection.type,
          tone: typeTone(connection.type),
        ),
        CatalogBadge(
          label: connection.authType,
          tone: typeTone(connection.authType),
        ),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo seguro',
          children: [
            _Notice(),
            const SizedBox(height: DelfosSpacing.md),
            CatalogDetailRow(label: 'Nome', value: connection.name),
            CatalogDetailRow(label: 'Descrição', value: connection.description),
            CatalogDetailRow(label: 'Provider', value: connection.provider),
            CatalogDetailRow(label: 'Tipo', value: connection.type),
            CatalogDetailRow(
              label: 'Source type',
              value: connection.sourceType,
            ),
            CatalogDetailRow(label: 'Status', value: connection.status),
            CatalogDetailRow(
              label: 'URL base',
              value: connection.safeBaseUrl,
              monospace: true,
            ),
            const SizedBox(height: DelfosSpacing.sm),
            Text(
              connectionMutationMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (canMutateConnection) ...[
              const SizedBox(height: DelfosSpacing.sm),
              DelfosButton(
                label: 'Editar metadados',
                icon: Icons.edit_outlined,
                onPressed: onEdit,
                variant: DelfosButtonVariant.secondary,
              ),
            ],
          ],
        ),
        CatalogDetailSection(
          title: 'Credencial e acesso',
          children: [
            CatalogDetailRow(
              label: 'Auth declarativo',
              value: connection.authType,
            ),
            CatalogDetailRow(
              label: 'credentialRef',
              value: connection.hasCredentialReference
                  ? 'Referência cadastrada na API'
                  : 'Não informado',
            ),
            const CatalogDetailLabel(label: 'Allowed headers'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: connection.allowedHeaders),
          ],
        ),
        ConnectionCredentialSection(
          connection: connection,
          credentials: credentials,
          canMutateAssociation: canMutateCredentialAssociation,
          associationContractSupported: associationContractSupported,
          permissionMessage: credentialAssociationMessage,
          onRetryCredentials: onRetryCredentials,
          onAssociate: onAssociateCredential,
          onRemoveAssociation: onRemoveCredentialAssociation,
        ).toSection(),
        CatalogDetailSection(
          title: 'Metadados sanitizados',
          children: [
            CatalogMetadataBlock(
              values: sanitizeConnectionMetadata(connection.metadata),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Datasets vinculados',
          children: [
            Text(
              'Este contrato de connections não retorna datasets vinculados. '
              'A relação continua disponível de forma segura nos datasets declarativos.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Auditoria foundation',
          children: [
            CatalogDetailRow(label: 'Tenant', value: connection.tenantId),
            CatalogDetailRow(label: 'ID completo', value: connection.id),
            CatalogDetailRow(label: 'Criado em', value: connection.createdAt),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: connection.updatedAt,
            ),
          ],
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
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
        'Connection declarativa nesta fase. Não há chamada externa real, '
        'validação real de credencial ou acesso a banco/API de cliente. '
        'Teste real de conexão, descoberta de schema e sync serão executados '
        'futuramente pelo delfos-connectors/local agent.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
      ),
    );
  }
}
