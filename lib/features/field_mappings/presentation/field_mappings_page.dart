import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../application/field_mappings_config_provider.dart';
import '../application/field_mappings_providers.dart';
import '../data/repositories/field_mappings_repository.dart';
import '../domain/field_mapping.dart';
import 'widgets/field_mapping_card.dart';
import 'widgets/field_mapping_detail_panel.dart';
import 'widgets/field_mapping_filtering.dart';
import 'widgets/field_mapping_form_dialog.dart';
import 'widgets/field_mapping_form_models.dart';
import 'widgets/field_mapping_stats.dart';
import 'widgets/field_mappings_state_scaffold.dart';

class FieldMappingsPage extends ConsumerStatefulWidget {
  const FieldMappingsPage({super.key});

  @override
  ConsumerState<FieldMappingsPage> createState() => _FieldMappingsPageState();
}

class _FieldMappingsPageState extends ConsumerState<FieldMappingsPage> {
  final _searchController = TextEditingController();
  String _selectedDataset = allFilterValue;
  String _selectedConnection = allFilterValue;
  String _selectedStatus = allFilterValue;
  GovernanceFilter _govFilter = GovernanceFilter.all;
  String? _selectedId;
  bool _routeFilterApplied = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeFilterApplied) {
      return;
    }

    final datasetKey = _routeDatasetKey();
    if (datasetKey != null && datasetKey.trim().isNotEmpty) {
      _selectedDataset = datasetKey.trim();
    }
    _routeFilterApplied = true;
  }

  String? _routeDatasetKey() {
    try {
      return GoRouterState.of(context).uri.queryParameters['datasetKey'];
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(fieldMappingsConfigProvider);
    final mappings = ref.watch(fieldMappingsProvider);

    if (!config.canReadFieldMappings) {
      return FieldMappingsStateScaffold(
        onRefresh: _refresh,
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return mappings.when(
      loading: () => FieldMappingsStateScaffold(
        onRefresh: _refresh,
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => FieldMappingsStateScaffold(
        onRefresh: _refresh,
        child: CatalogErrorView(error: error, onRetry: _refresh),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(List<FieldMapping> items, FieldMappingsConfig config) {
    final mutationContract = ref.watch(fieldMappingsMutationContractProvider);
    final canMutate = config.canMutateFieldMappings && mutationContract;
    var filtered = filterFieldMappings(
      items: items,
      query: _searchController.text,
      selectedDataset: _selectedDataset,
      selectedConnection: _selectedConnection,
      selectedStatus: _selectedStatus,
    );

    // Apply governance filter
    if (_govFilter != GovernanceFilter.all) {
      filtered = filtered
          .where(
            (m) => CatalogGovernanceFilters.matchesFilter(
              _govFilter,
              m,
              getStatus: (m) => m.status,
              getDescription: (_) => null,
            ),
          )
          .toList();
    }

    final selected = selectedFieldMapping(
      filtered,
      selectedId: _selectedId,
      implicitSelection:
          MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile,
    );

    return CatalogPageScaffold(
      title: 'De-Para de Campos',
      description:
          'Gerencie mapeamentos declarativos entre origem e campos lógicos.',
      totalLabel: 'mapeamentos',
      totalValue: items.length,
      stats: buildFieldMappingStats(items),
      onRefresh: _refresh,
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canMutate) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Novo mapeamento',
                icon: Icons.add,
                onPressed: _createMapping,
              ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogGovernanceFilters(
            selected: _govFilter,
            onChanged: (f) => setState(() => _govFilter = f),
            counts: CatalogGovernanceFilters.computeCounts(
              items: items,
              getStatus: (m) => m.status,
              getDescription: (_) => null,
              getTags: (_) => const [],
            ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          CatalogToolbar(
            searchController: _searchController,
            searchHint: 'Buscar por dataset, origem, destino ou ID',
            onSearchChanged: (_) => setState(() {}),
            resultLabel: '${filtered.length} de ${items.length} resultados',
            filters: [
              CatalogFilterChips(
                label: 'Dataset',
                selectedValue: _selectedDataset,
                options: buildFilterOptions(
                  items.map((item) => item.datasetKey),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedDataset = value),
              ),
              CatalogFilterChips(
                label: 'Fonte',
                selectedValue: _selectedConnection,
                options: buildFilterOptions(
                  items.map((item) => item.connectionId ?? 'sem connection'),
                  allLabel: 'Todas',
                ),
                onSelected: (value) {
                  setState(() => _selectedConnection = value);
                },
              ),
              CatalogFilterChips(
                label: 'Status',
                selectedValue: _selectedStatus,
                options: buildFilterOptions(
                  items.map((item) => item.status),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedStatus = value),
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          isFiltered: items.isNotEmpty,
          onClearFilters: _clearFilters,
          emptyIcon: Icons.swap_horiz_outlined,
          emptyActions: items.isEmpty && canMutate
              ? [
                  PremiumStateAction(
                    label: 'Criar primeiro mapeamento',
                    icon: Icons.add,
                    onPressed: _createMapping,
                  ),
                ]
              : const [],
          emptyFootnote: const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            compact: true,
          ),
          emptyTitle: items.isEmpty
              ? 'Nenhum mapeamento cadastrado'
              : 'Nenhum mapeamento corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie um De-Para declarativo para um dataset foundation. '
                  'Nenhuma validação real contra fonte externa é executada.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final mapping in filtered)
              FieldMappingCard(
                mapping: mapping,
                isSelected: selected?.id == mapping.id,
                onSelected: () => setState(() => _selectedId = mapping.id),
              ),
          ],
        ),
        detail: selected == null
            ? null
            : FieldMappingDetailPanel(
                mapping: selected,
                canMutate: canMutate,
                mutationMessage: mutationContract
                    ? config.mutationMessage
                    : 'Contrato atual da API não permite mutações nesta tela.',
                onEdit: () => _editMapping(selected),
                onDeactivate: () => _confirmDeactivate(selected),
              ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedDataset = allFilterValue;
      _selectedConnection = allFilterValue;
      _selectedStatus = allFilterValue;
      _govFilter = GovernanceFilter.all;
    });
  }

  Future<void> _createMapping() async {
    final config = ref.read(fieldMappingsConfigProvider);
    final result = await _showForm(
      title: 'Novo De-Para declarativo',
      submitLabel: 'Criar',
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        await ref.read(fieldMappingsRepositoryProvider).createFieldMapping(
              FieldMappingDraft(
                tenantId: config.tenantId,
                connectionId: result.connectionId,
                datasetKey: result.datasetKey,
                sourcePath: result.sourcePath,
                targetField: result.targetField,
                targetType: result.targetType,
                required: result.required,
                transform: result.transform,
                status: result.status,
              ),
            );
        _refresh();
      },
      fallbackMessage: 'Não foi possível criar o mapeamento.',
    );
  }

  Future<void> _editMapping(FieldMapping mapping) async {
    final result = await _showForm(
      title: 'Editar De-Para declarativo',
      submitLabel: 'Salvar',
      initialMapping: mapping,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        await ref.read(fieldMappingsRepositoryProvider).updateFieldMapping(
              tenantId: mapping.tenantId,
              id: mapping.id,
              update: FieldMappingUpdate(
                connectionId: result.connectionId,
                datasetKey: result.datasetKey,
                sourcePath: result.sourcePath,
                targetField: result.targetField,
                targetType: result.targetType,
                required: result.required,
                transform: result.transform,
                status: result.status,
              ),
            );
        _refresh();
      },
      fallbackMessage: 'Não foi possível atualizar o mapeamento.',
    );
  }

  Future<FieldMappingFormResult?> _showForm({
    required String title,
    required String submitLabel,
    FieldMapping? initialMapping,
  }) {
    return showDialog<FieldMappingFormResult>(
      context: context,
      builder: (context) => FieldMappingFormDialog(
        title: title,
        submitLabel: submitLabel,
        initialMapping: initialMapping,
      ),
    );
  }

  Future<void> _confirmDeactivate(FieldMapping mapping) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desativar mapeamento'),
        content: const Text(
          'O mapeamento será marcado como inactive. Nenhuma validação real '
          'contra fonte externa será executada.',
        ),
        actions: [
          DelfosButton(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
            variant: DelfosButtonVariant.ghost,
          ),
          DelfosButton(
            label: 'Desativar',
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
      () async {
        await ref.read(fieldMappingsRepositoryProvider).deactivateFieldMapping(
              tenantId: mapping.tenantId,
              id: mapping.id,
            );
        _refresh();
      },
      fallbackMessage: 'Não foi possível desativar o mapeamento.',
    );
  }

  Future<void> _runMutation(
    Future<void> Function() mutation, {
    required String fallbackMessage,
  }) async {
    try {
      await mutation();
    } catch (error) {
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

  void _refresh() => ref.invalidate(fieldMappingsProvider);

  void _showSafeMessage(String message) {
    if (!mounted) {
      return;
    }

    DelfosToast.showError(context, message: message);
  }
}
