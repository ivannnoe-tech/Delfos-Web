import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../credentials/domain/credential.dart';
import '../../application/connection_credentials_provider.dart';
import '../../domain/connection.dart';

class ConnectionCredentialSection {
  const ConnectionCredentialSection({
    required this.connection,
    required this.credentials,
    required this.canMutateAssociation,
    required this.associationContractSupported,
    required this.permissionMessage,
    required this.onRetryCredentials,
    required this.onAssociate,
    required this.onRemoveAssociation,
  });

  final Connection connection;
  final AsyncValue<List<Credential>> credentials;
  final bool canMutateAssociation;
  final bool associationContractSupported;
  final String permissionMessage;
  final VoidCallback onRetryCredentials;
  final VoidCallback onAssociate;
  final VoidCallback onRemoveAssociation;

  CatalogDetailSection toSection() {
    return CatalogDetailSection(
      title: 'Credencial',
      children: [
        _AssociationNotice(
          associationContractSupported: associationContractSupported,
        ),
        const SizedBox(height: DelfosSpacing.md),
        credentials.when(
          loading: () => const _CredentialLoading(),
          error: (error, stackTrace) => _CredentialError(
            error: error,
            onRetry: onRetryCredentials,
          ),
          data: (items) => _CredentialData(
            connection: connection,
            associatedCredential: findCredentialForConnection(
              credentials: items,
              connectionId: connection.id,
            ),
          ),
        ),
        const SizedBox(height: DelfosSpacing.md),
        _PermissionMessage(message: permissionMessage),
        if (canMutateAssociation) ...[
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.sm,
            children: [
              DelfosButton(
                label: 'Associar credencial',
                icon: Icons.link_outlined,
                onPressed: onAssociate,
                variant: DelfosButtonVariant.secondary,
              ),
              if (connection.hasCredentialReference)
                DelfosButton(
                  label: 'Remover associação',
                  icon: Icons.link_off_outlined,
                  onPressed: onRemoveAssociation,
                  variant: DelfosButtonVariant.destructive,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PermissionMessage extends StatelessWidget {
  const _PermissionMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}

class _CredentialData extends StatelessWidget {
  const _CredentialData({
    required this.connection,
    required this.associatedCredential,
  });

  final Connection connection;
  final Credential? associatedCredential;

  @override
  Widget build(BuildContext context) {
    final credential = associatedCredential;
    if (credential == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CatalogDetailRow(
            label: 'Estado',
            value: connection.hasCredentialReference
                ? 'Credencial associada'
                : 'Sem credencial associada',
          ),
          CatalogDetailRow(
            label: 'Detalhe seguro',
            value: connection.hasCredentialReference
                ? 'A API de connections retorna apenas hasCredentialReference.'
                : 'Nenhuma referência cadastrada na connection.',
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CatalogBadge(
          label: 'Credencial associada',
          tone: CatalogBadgeTone.info,
          icon: Icons.key_outlined,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        CatalogDetailRow(label: 'Nome', value: credential.name),
        CatalogDetailRow(label: 'Tipo', value: credential.type),
        CatalogDetailRow(label: 'Provider', value: credential.safeProvider),
        CatalogDetailRow(label: 'Status', value: credential.status),
        CatalogDetailRow(
          label: 'Masked preview',
          value: credential.maskedPreview,
          monospace: true,
        ),
        CatalogDetailRow(
          label: 'credentialRef',
          value: credential.credentialRef,
          monospace: true,
        ),
      ],
    );
  }
}

class _CredentialLoading extends StatelessWidget {
  const _CredentialLoading();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Text(
          'Carregando credenciais disponíveis',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _CredentialError extends StatelessWidget {
  const _CredentialError({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError ? error as AppError : null;
    final details = [
      appError?.message ?? 'Não foi possível carregar credenciais.',
      if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
      if (appError?.correlationId != null)
        'Correlation ID: ${appError!.correlationId}',
    ].join('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          details,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        DelfosButton(
          label: 'Tentar novamente',
          icon: Icons.refresh,
          onPressed: onRetry,
          variant: DelfosButtonVariant.secondary,
        ),
      ],
    );
  }
}

class _AssociationNotice extends StatelessWidget {
  const _AssociationNotice({
    required this.associationContractSupported,
  });

  final bool associationContractSupported;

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
        associationContractSupported
            ? 'Associação declarativa. Vincular uma credencial não executa teste real de conexão.'
            : 'O contrato atual da API não permite alterar credentialRef nesta tela.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
      ),
    );
  }
}
