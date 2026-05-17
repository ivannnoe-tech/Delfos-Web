import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../application/connection_credentials_provider.dart';
import '../application/connections_config_provider.dart';
import '../application/connections_providers.dart';
import '../data/repositories/connections_repository.dart';
import '../domain/connection.dart';
import 'widgets/connection_card.dart';
import 'widgets/connection_credential_actions.dart';
import 'widgets/connection_detail_panel.dart';
import 'widgets/connection_filtering.dart';
import 'widgets/connection_form_dialog.dart';
import 'widgets/connection_form_models.dart';
import 'widgets/connection_stats.dart';
import 'widgets/connections_state_scaffold.dart';

class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  final _searchController = TextEditingController();
  String _selectedStatus = allFilterValue;
  String _selectedType = allFilterValue;
  String _selectedAuthType = allFilterValue;
  GovernanceFilter _govFilter = GovernanceFilter.all;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(connectionsConfigProvider);
    final connections = ref.watch(connectionsProvider);

    if (!config.canReadConnections) {
      return ConnectionsStateScaffold(
        onRefresh: () => ref.invalidate(connectionsProvider),
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return connections.when(
      loading: () => ConnectionsStateScaffold(
        onRefresh: () => ref.invalidate(connectionsProvider),
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => ConnectionsStateScaffold(
        onRefresh: () => ref.invalidate(connectionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(connectionsProvider),
        ),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(List<Connection> items, ConnectionsConfig config) {
    final credentials = ref.watch(connectionCredentialsProvider);
    final associationContractSupported =
        ref.watch(connectionCredentialAssociationContractProvider);
    var filtered = filterConnections(
      items: items,
      query: _searchController.text,
      selectedStatus: _selectedStatus,
      selectedType: _selectedType,
      selectedAuthType: _selectedAuthType,
    );

    // Apply governance filter
    if (_govFilter != GovernanceFilter.all) {
      filtered = filtered
          .where(
            (c) => CatalogGovernanceFilters.matchesFilter(
              _govFilter,
              c,
              getStatus: (c) => c.status,
              getDescription: (c) => c.description,
            ),
          )
          .toList();
    }

    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = selectedConnection(
      filtered,
      selectedId: _selectedId,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Fontes de dados',
      description:
          'Gerencie conexões declarativas usadas por datasets e mapeamentos.',
      totalLabel: 'fontes',
      totalValue: items.length,
      onRefresh: () => ref.invalidate(connectionsProvider),
      stats: buildConnectionStats(items),
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canMutateConnections) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Nova conexão',
                icon: Icons.add,
                onPressed: _createConnection,
              ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogGovernanceFilters(
            selected: _govFilter,
            onChanged: (f) => setState(() => _govFilter = f),
            counts: CatalogGovernanceFilters.computeCounts(
              items: items,
              getStatus: (c) => c.status,
              getDescription: (c) => c.description,
              getTags: (_) => const [],
            ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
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
                label: 'Auth',
                selectedValue: _selectedAuthType,
                options: buildFilterOptions(
                  items.map((item) => item.authType),
                  allLabel: 'Todos',
                ),
                onSelected: (value) {
                  setState(() => _selectedAuthType = value);
                },
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          isFiltered: items.isNotEmpty,
          onClearFilters: _clearFilters,
          emptyIcon: Icons.cable_outlined,
          emptyActions: items.isEmpty && config.canMutateConnections
              ? [
                  PremiumStateAction(
                    label: 'Criar primeira conexão',
                    icon: Icons.add,
                    onPressed: _createConnection,
                  ),
                ]
              : const [],
          emptyFootnote: const PhaseSafeNotice(
            kind: PhaseNoticeKind.noRealExecution,
            compact: true,
          ),
          emptyTitle: items.isEmpty
              ? 'Nenhuma fonte cadastrada'
              : 'Nenhuma fonte corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie uma connection declarativa segura para este tenant. '
                  'Nenhuma conexão real é estabelecida.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final connection in filtered)
              ConnectionCard(
                connection: connection,
                isSelected: selected?.id == connection.id,
                onSelected: () => setState(() => _selectedId = connection.id),
              ),
          ],
        ),
        detail: selected == null
            ? null
            : ConnectionDetailPanel(
                connection: selected,
                credentials: credentials,
                canMutateCredentialAssociation:
                    config.canMutateCredentialAssociation &&
                        associationContractSupported,
                associationContractSupported: associationContractSupported,
                credentialAssociationMessage: associationContractSupported
                    ? config.credentialAssociationMessage
                    : 'Contrato atual da API não permite alterar credentialRef.',
                canMutateConnection: config.canMutateConnections,
                connectionMutationMessage: config.mutationMessage,
                onRetryCredentials: () {
                  ref.invalidate(connectionCredentialsProvider);
                },
                onEdit: () => _editConnection(selected),
                onAssociateCredential: () => _associateCredential(selected),
                onRemoveCredentialAssociation: () {
                  _confirmRemoveCredentialAssociation(selected);
                },
              ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = allFilterValue;
      _selectedType = allFilterValue;
      _selectedAuthType = allFilterValue;
      _govFilter = GovernanceFilter.all;
    });
  }

  Future<void> _createConnection() async {
    final config = ref.read(connectionsConfigProvider);
    final result = await showDialog<ConnectionFormResult>(
      context: context,
      builder: (context) {
        return const ConnectionFormDialog(
          title: 'Nova conexão declarativa',
          submitLabel: 'Criar',
          createMode: true,
        );
      },
    );
    if (result == null) {
      return;
    }

    final draft = ConnectionDraft(
      tenantId: config.tenantId,
      name: result.name,
      type: result.type ?? connectionTypes.first,
      baseUrl: result.baseUrl ?? '',
      authType: result.authType ?? connectionAuthTypes.first,
      credentialRef: result.credentialRef,
      allowedHeaders: result.allowedHeaders,
      metadata: result.metadata,
      status: result.status,
    );

    await _runMutation(() async {
      await ref.read(connectionsRepositoryProvider).createConnection(draft);
      ref.invalidate(connectionsProvider);
    });
  }

  Future<void> _editConnection(Connection connection) async {
    final result = await showDialog<ConnectionFormResult>(
      context: context,
      builder: (context) {
        return ConnectionFormDialog(
          title: 'Editar metadados seguros',
          submitLabel: 'Salvar',
          initialConnection: connection,
        );
      },
    );
    if (result == null) {
      return;
    }

    await _runMutation(() async {
      await ref.read(connectionsRepositoryProvider).updateConnection(
            tenantId: connection.tenantId,
            id: connection.id,
            update: ConnectionSafeUpdate(
              name: result.name,
              allowedHeaders: result.allowedHeaders,
              metadata: result.metadata,
              status: result.status,
            ),
          );
      ref.invalidate(connectionsProvider);
    });
  }

  Future<void> _associateCredential(Connection connection) async {
    await ConnectionCredentialActions.associate(
      context: context,
      ref: ref,
      connection: connection,
      runMutation: _runMutation,
      showSafeMessage: _showSafeMessage,
    );
  }

  Future<void> _confirmRemoveCredentialAssociation(
    Connection connection,
  ) async {
    await ConnectionCredentialActions.confirmRemove(
      context: context,
      ref: ref,
      connection: connection,
      runMutation: _runMutation,
    );
  }

  Future<void> _runMutation(
    Future<void> Function() mutation, {
    String fallbackMessage = 'Não foi possível salvar a connection.',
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

      _showSafeMessage(message);
    }
  }

  void _showSafeMessage(String message) {
    if (!mounted) {
      return;
    }

    DelfosToast.showError(context, message: message);
  }
}
