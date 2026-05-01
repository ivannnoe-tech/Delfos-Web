import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../application/connections_config_provider.dart';
import '../application/connections_providers.dart';
import '../data/repositories/connections_repository.dart';
import '../domain/connection.dart';
import 'widgets/connection_card.dart';
import 'widgets/connection_detail_panel.dart';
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
        child: const DelfosLoadingState(message: 'Carregando fontes de dados'),
      ),
      error: (error, stackTrace) => ConnectionsStateScaffold(
        onRefresh: () => ref.invalidate(connectionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(connectionsProvider),
        ),
      ),
      data: (items) => _buildContent(items),
    );
  }

  Widget _buildContent(List<Connection> items) {
    final filtered = _filter(items);
    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = _selectedConnection(
      filtered,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Fontes de Dados',
      description:
          'Gerencie conexoes declarativas usadas por datasets e mapeamentos.',
      totalLabel: 'fontes',
      totalValue: items.length,
      onRefresh: () => ref.invalidate(connectionsProvider),
      stats: buildConnectionStats(items),
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: DelfosButton(
              label: 'Nova conexao',
              icon: Icons.add,
              onPressed: _createConnection,
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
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
          emptyTitle: items.isEmpty
              ? 'Nenhuma fonte cadastrada'
              : 'Nenhuma fonte corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie uma connection declarativa segura para este tenant.'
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
                onEdit: () => _editConnection(selected),
              ),
      ),
    );
  }

  List<Connection> _filter(List<Connection> items) {
    return items.where((item) {
      final matchesSearch = matchesCatalogSearch(
        query: _searchController.text,
        name: item.name,
        key: '${item.id} ${item.provider} ${item.type} ${item.authType}',
        tags: [
          item.sourceType,
          if (item.description != null) item.description!,
          if (item.environment != null) item.environment!,
        ],
      );
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;
      final matchesType =
          _selectedType == allFilterValue || item.type == _selectedType;
      final matchesAuth = _selectedAuthType == allFilterValue ||
          item.authType == _selectedAuthType;

      return matchesSearch && matchesStatus && matchesType && matchesAuth;
    }).toList(growable: false);
  }

  Connection? _selectedConnection(
    List<Connection> items, {
    required bool implicitSelection,
  }) {
    if (items.isEmpty) {
      return null;
    }

    for (final item in items) {
      if (item.id == _selectedId) {
        return item;
      }
    }

    if (!implicitSelection) {
      return null;
    }

    return items.first;
  }

  Future<void> _createConnection() async {
    final config = ref.read(connectionsConfigProvider);
    final result = await showDialog<ConnectionFormResult>(
      context: context,
      builder: (context) {
        return const ConnectionFormDialog(
          title: 'Nova conexao declarativa',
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

  Future<void> _runMutation(Future<void> Function() mutation) async {
    try {
      await mutation();
    } catch (error) {
      if (!mounted) {
        return;
      }

      final appError = error is AppError ? error : null;
      final message = [
        appError?.message ?? 'Nao foi possivel salvar a connection.',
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
