import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../credentials/domain/credential.dart';
import '../../application/connection_credentials_provider.dart';
import '../../application/connections_providers.dart';
import '../../data/repositories/connections_repository.dart';
import '../../domain/connection.dart';
import 'connection_credential_selector_dialog.dart';

typedef ConnectionMutationRunner = Future<void> Function(
  Future<void> Function() mutation, {
  String fallbackMessage,
});

typedef SafeMessagePresenter = void Function(String message);

class ConnectionCredentialActions {
  const ConnectionCredentialActions._();

  static Future<void> associate({
    required BuildContext context,
    required WidgetRef ref,
    required Connection connection,
    required ConnectionMutationRunner runMutation,
    required SafeMessagePresenter showSafeMessage,
  }) async {
    final credentials = ref.read(connectionCredentialsProvider);
    final items = credentials.valueOrNull;
    if (items == null) {
      showSafeMessage('Aguarde o carregamento de credenciais disponíveis.');
      return;
    }

    final selectedCredential = await showDialog<Credential>(
      context: context,
      builder: (context) {
        return ConnectionCredentialSelectorDialog(credentials: items);
      },
    );
    if (selectedCredential == null) {
      return;
    }

    await runMutation(
      () async {
        await ref.read(connectionsRepositoryProvider).associateCredential(
              tenantId: connection.tenantId,
              id: connection.id,
              credentialRef: selectedCredential.credentialRef,
            );
        ref.invalidate(connectionsProvider);
        ref.invalidate(connectionCredentialsProvider);
      },
      fallbackMessage: 'Não foi possível associar a credencial.',
    );
  }

  static Future<void> confirmRemove({
    required BuildContext context,
    required WidgetRef ref,
    required Connection connection,
    required ConnectionMutationRunner runMutation,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover associação'),
        content: const Text(
          'A connection ficara sem credentialRef declarativo. Nenhum segredo '
          'será exibido, recuperado ou testado por esta ação.',
        ),
        actions: [
          DelfosButton(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
            variant: DelfosButtonVariant.ghost,
          ),
          DelfosButton(
            label: 'Remover',
            icon: Icons.link_off_outlined,
            onPressed: () => Navigator.of(context).pop(true),
            variant: DelfosButtonVariant.destructive,
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await runMutation(
      () async {
        await ref
            .read(connectionsRepositoryProvider)
            .removeCredentialAssociation(
              tenantId: connection.tenantId,
              id: connection.id,
            );
        ref.invalidate(connectionsProvider);
        ref.invalidate(connectionCredentialsProvider);
      },
      fallbackMessage: 'Não foi possível remover a associação.',
    );
  }
}
