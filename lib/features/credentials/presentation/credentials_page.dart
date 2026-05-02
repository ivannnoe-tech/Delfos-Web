import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../application/credentials_config_provider.dart';
import '../application/credentials_providers.dart';
import '../data/repositories/credentials_repository.dart';
import '../domain/credential.dart';
import 'widgets/credential_card.dart';
import 'widgets/credential_detail_panel.dart';
import 'widgets/credential_filtering.dart';
import 'widgets/credential_form_dialog.dart';
import 'widgets/credential_form_models.dart';
import 'widgets/credential_stats.dart';
import 'widgets/credentials_state_scaffold.dart';

class CredentialsPage extends ConsumerStatefulWidget {
  const CredentialsPage({super.key});

  @override
  ConsumerState<CredentialsPage> createState() => _CredentialsPageState();
}

class _CredentialsPageState extends ConsumerState<CredentialsPage> {
  final _searchController = TextEditingController();
  String _selectedStatus = allFilterValue;
  String _selectedType = allFilterValue;
  String _selectedProvider = allFilterValue;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(credentialsConfigProvider);
    final credentials = ref.watch(credentialsProvider);

    if (!config.canReadCredentials) {
      return CredentialsStateScaffold(
        onRefresh: _refreshCredentials,
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return credentials.when(
      loading: () => CredentialsStateScaffold(
        onRefresh: _refreshCredentials,
        child: const DelfosLoadingState(message: 'Carregando credenciais'),
      ),
      error: (error, stackTrace) => CredentialsStateScaffold(
        onRefresh: _refreshCredentials,
        child: CatalogErrorView(
          error: error,
          onRetry: _refreshCredentials,
        ),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(List<Credential> items, CredentialsConfig config) {
    final filtered = filterCredentials(
      items: items,
      query: _searchController.text,
      selectedStatus: _selectedStatus,
      selectedType: _selectedType,
      selectedProvider: _selectedProvider,
    );
    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = selectedCredential(
      filtered,
      selectedId: _selectedId,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Credenciais',
      description:
          'Gerencie referências protegidas usadas por fontes declarativas.',
      totalLabel: 'credenciais',
      totalValue: items.length,
      onRefresh: _refreshCredentials,
      stats: buildCredentialStats(items),
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canMutateSensitiveCredentials) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Nova credencial',
                icon: Icons.add,
                onPressed: _createCredential,
              ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogToolbar(
            searchController: _searchController,
            searchHint: 'Buscar por nome, provider, tipo ou ID',
            onSearchChanged: (_) => setState(() {}),
            resultLabel: '${filtered.length} de ${items.length} resultados',
            filters: [
              CatalogFilterChips(
                label: 'Status',
                selectedValue: _selectedStatus,
                options: buildFilterOptions(
                  items.map((item) => item.status),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedStatus = value),
              ),
              CatalogFilterChips(
                label: 'Tipo',
                selectedValue: _selectedType,
                options: buildFilterOptions(
                  items.map((item) => item.type),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedType = value),
              ),
              CatalogFilterChips(
                label: 'Provider',
                selectedValue: _selectedProvider,
                options: buildFilterOptions(
                  items.map((item) => item.safeProvider),
                  allLabel: 'Todos',
                ),
                onSelected: (value) {
                  setState(() => _selectedProvider = value);
                },
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          emptyTitle: items.isEmpty
              ? 'Nenhuma credencial cadastrada'
              : 'Nenhuma credencial corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie uma credencial protegida somente se a role temporária permitir.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final credential in filtered)
              CredentialCard(
                credential: credential,
                isSelected: selected?.id == credential.id,
                onSelected: () => setState(() => _selectedId = credential.id),
              ),
          ],
        ),
        detail: selected == null
            ? null
            : CredentialDetailPanel(
                credential: selected,
                canMutate: config.canMutateSensitiveCredentials,
                mutationMessage: config.sensitiveMutationMessage,
                onRotate: () => _rotateCredential(selected),
                onRevoke: () => _confirmRevokeCredential(selected),
              ),
      ),
    );
  }

  void _refreshCredentials() => ref.invalidate(credentialsProvider);

  Future<void> _createCredential() async {
    final config = ref.read(credentialsConfigProvider);
    final result = await showDialog<CredentialFormResult>(
      context: context,
      builder: (context) => const CredentialFormDialog(),
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      fallbackMessage: 'Não foi possível criar a credencial.',
      mutation: () async {
        await ref.read(credentialsRepositoryProvider).createCredential(
              CredentialDraft(
                tenantId: config.tenantId,
                connectionId: result.connectionId,
                type: result.type,
                provider: result.provider,
                name: result.name,
                secretValue: result.secretValue,
              ),
            );
        ref.invalidate(credentialsProvider);
      },
    );
  }

  Future<void> _rotateCredential(Credential credential) async {
    final result = await showDialog<CredentialSecretResult>(
      context: context,
      builder: (context) => CredentialSecretDialog(
        credentialName: credential.name,
      ),
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      fallbackMessage: 'Não foi possível rotacionar a credencial.',
      mutation: () async {
        await ref.read(credentialsRepositoryProvider).rotateCredential(
              tenantId: credential.tenantId,
              id: credential.id,
              rotation: CredentialRotation(secretValue: result.secretValue),
            );
        ref.invalidate(credentialsProvider);
      },
    );
  }

  Future<void> _confirmRevokeCredential(Credential credential) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revogar credencial'),
        content: Text(
          'A credencial "${credential.name}" será marcada como revoked. '
          'Nenhum segredo será exibido ou recuperado por esta ação.',
        ),
        actions: [
          DelfosButton(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
            variant: DelfosButtonVariant.ghost,
          ),
          DelfosButton(
            label: 'Revogar',
            icon: Icons.block_outlined,
            onPressed: () => Navigator.of(context).pop(true),
            variant: DelfosButtonVariant.destructive,
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await _runMutation(
      fallbackMessage: 'Não foi possível revogar a credencial.',
      mutation: () async {
        await ref.read(credentialsRepositoryProvider).revokeCredential(
              tenantId: credential.tenantId,
              id: credential.id,
            );
        ref.invalidate(credentialsProvider);
      },
    );
  }

  Future<void> _runMutation({
    required String fallbackMessage,
    required Future<void> Function() mutation,
  }) async {
    try {
      await mutation();
    } catch (error) {
      if (!mounted) {
        return;
      }

      final appError = error is AppError ? error : null;
      final message = [
        appError?.message ?? fallbackMessage,
        if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
        if (appError?.correlationId != null)
          'Correlation ID: ${appError!.correlationId}',
      ].join('\n');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
}
