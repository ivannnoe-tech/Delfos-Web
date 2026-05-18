import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../application/semantic_models_providers.dart';
import '../data/repositories/semantic_models_repository.dart';
import '../domain/semantic_model.dart';
import 'widgets/semantic_model_detail_panel.dart';
import 'widgets/semantic_model_form_drawer.dart';

class SemanticModelsPage extends ConsumerStatefulWidget {
  const SemanticModelsPage({super.key});

  @override
  ConsumerState<SemanticModelsPage> createState() => _SemanticModelsPageState();
}

class _SemanticModelsPageState extends ConsumerState<SemanticModelsPage> {
  final _searchController = TextEditingController();
  String _selectedStatus = allFilterValue;
  GovernanceFilter _govFilter = GovernanceFilter.all;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(dataCatalogConfigProvider);
    final models = ref.watch(semanticModelsProvider);

    if (!config.canReadCatalog) {
      return _StateScaffold(
        onRefresh: () => ref.invalidate(semanticModelsProvider),
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return models.when(
      loading: () => _StateScaffold(
        onRefresh: () => ref.invalidate(semanticModelsProvider),
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(semanticModelsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(semanticModelsProvider),
        ),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(List<SemanticModel> items, DataCatalogConfig config) {
    var filtered = _filter(items);

    if (_govFilter != GovernanceFilter.all) {
      filtered = filtered
          .where(
            (m) => CatalogGovernanceFilters.matchesFilter(
              _govFilter,
              m,
              getStatus: (m) => m.status,
              getDescription: (m) => m.description,
            ),
          )
          .toList();
    }

    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected =
        _selectedModel(filtered, implicitSelection: implicitSelection);

    return CatalogPageScaffold(
      title: 'Camada semântica',
      description:
          'Modelos semânticos declarativos — measures, dimensions e glossário. '
          'Metadata-only, sem execução real.',
      totalLabel: 'modelos',
      totalValue: items.length,
      onRefresh: () => ref.invalidate(semanticModelsProvider),
      stats: [
        CatalogStat(
          label: 'Certificados',
          value: '${items.where((m) => m.status == 'certified').length}',
          description: 'status certified',
          icon: Icons.workspace_premium_outlined,
          tone: CatalogBadgeTone.success,
        ),
        CatalogStat(
          label: 'Measures',
          value: '${items.fold<int>(0, (sum, m) => sum + m.measureCount)}',
          description: 'declaradas',
          icon: Icons.functions_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Dimensions',
          value: '${items.fold<int>(0, (sum, m) => sum + m.dimensionCount)}',
          description: 'declaradas',
          icon: Icons.category_outlined,
          tone: CatalogBadgeTone.info,
        ),
        CatalogStat(
          label: 'Glossário',
          value: '${items.fold<int>(0, (sum, m) => sum + m.glossaryCount)}',
          description: 'termos',
          icon: Icons.menu_book_outlined,
          tone: CatalogBadgeTone.neutral,
        ),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canMutateSemanticModels) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Novo modelo semântico',
                icon: Icons.add,
                onPressed: () => _createModel(config),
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
              getDescription: (m) => m.description,
              getTags: (m) => m.tags,
            ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          CatalogToolbar(
            searchController: _searchController,
            searchHint: 'Buscar por nome, chave ou tag',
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
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          isFiltered: items.isNotEmpty,
          onClearFilters: _clearFilters,
          emptyIcon: Icons.schema_outlined,
          emptyActions: items.isEmpty && config.canMutateSemanticModels
              ? [
                  PremiumStateAction(
                    label: 'Criar primeiro modelo semântico',
                    icon: Icons.add,
                    onPressed: () => _createModel(config),
                  ),
                ]
              : const [],
          emptyFootnote: const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            compact: true,
          ),
          emptyTitle: items.isEmpty
              ? 'Nenhum modelo semântico encontrado'
              : 'Nenhum modelo corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie um modelo semântico declarativo para este tenant. '
                  'Nenhuma query, SQL ou semantic engine real é executada.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final model in filtered)
              CatalogEntityCard(
                title: model.name,
                subtitle: model.modelKey,
                keyMono: model.modelKey,
                description: model.description,
                leadingIcon: Icons.schema_outlined,
                leadingTone: statusTone(model.status),
                isSelected: selected?.id == model.id,
                onTap: () => setState(() => _selectedId = model.id),
                badges: [
                  GovernanceStatusBadge(status: model.status, compact: true),
                  CatalogBadge(
                    label: model.status,
                    tone: statusTone(model.status),
                  ),
                ],
                metaItems: [
                  CatalogMetaItem(
                    label: '${model.measureCount} measures',
                    icon: Icons.functions_outlined,
                  ),
                  CatalogMetaItem(
                    label: '${model.dimensionCount} dimensions',
                    icon: Icons.category_outlined,
                  ),
                  CatalogMetaItem(
                    label: '${model.glossaryCount} termos',
                    icon: Icons.menu_book_outlined,
                  ),
                ],
                tags: safeCatalogTags(model.tags),
              ),
          ],
        ),
        detail: selected == null
            ? null
            : SemanticModelDetailPanel(
                model: selected,
                canMutate: config.canMutateSemanticModels,
                mutationMessage: config.semanticModelMutationMessage,
                onEdit: () => _editModel(selected),
                onArchive: () => _confirmArchive(selected),
              ),
      ),
    );
  }

  List<SemanticModel> _filter(List<SemanticModel> items) {
    return items.where((item) {
      final matchesSearch = matchesCatalogSearch(
        query: _searchController.text,
        name: item.name,
        key: item.modelKey,
        tags: item.tags,
      );
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList(growable: false);
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = allFilterValue;
      _govFilter = GovernanceFilter.all;
    });
  }

  SemanticModel? _selectedModel(
    List<SemanticModel> items, {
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
    return implicitSelection ? items.first : null;
  }

  Future<void> _createModel(DataCatalogConfig config) async {
    final result = await SemanticModelFormDrawer.show(
      context,
      title: 'Novo modelo semântico',
      submitLabel: 'Criar modelo',
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final created = await ref
            .read(semanticModelsRepositoryProvider)
            .createSemanticModel(result.toDraft(config.tenantId));
        if (mounted) {
          setState(() => _selectedId = created.id);
        }
        ref.invalidate(semanticModelsProvider);
      },
      fallbackMessage: 'Não foi possível criar o modelo semântico.',
    );
  }

  Future<void> _editModel(SemanticModel model) async {
    final result = await SemanticModelFormDrawer.show(
      context,
      title: 'Editar modelo semântico',
      submitLabel: 'Salvar modelo',
      initialModel: model,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final updated = await ref
            .read(semanticModelsRepositoryProvider)
            .updateSemanticModel(
              tenantId: model.tenantId,
              semanticModelId: model.id,
              update: result.toUpdate(),
            );
        if (mounted) {
          setState(() => _selectedId = updated.id);
        }
        ref.invalidate(semanticModelsProvider);
      },
      fallbackMessage: 'Não foi possível atualizar o modelo semântico.',
    );
  }

  Future<void> _confirmArchive(SemanticModel model) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arquivar modelo semântico'),
        content: const Text(
          'O modelo semântico será arquivado de forma declarativa. Nenhuma '
          'query, SQL ou semantic engine real será executada.',
        ),
        actions: [
          DelfosButton(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
            variant: DelfosButtonVariant.ghost,
          ),
          DelfosButton(
            label: 'Arquivar',
            icon: Icons.archive_outlined,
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
        await ref.read(semanticModelsRepositoryProvider).archiveSemanticModel(
              tenantId: model.tenantId,
              semanticModelId: model.id,
            );
        if (mounted) {
          setState(() => _selectedId = null);
        }
        ref.invalidate(semanticModelsProvider);
      },
      fallbackMessage: 'Não foi possível arquivar o modelo semântico.',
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
      if (mounted) {
        DelfosToast.showError(context, message: message);
      }
    }
  }
}

class _StateScaffold extends StatelessWidget {
  const _StateScaffold({required this.onRefresh, required this.child});

  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CatalogPageScaffold(
      title: 'Camada semântica',
      description:
          'Modelos semânticos declarativos — measures, dimensions e glossário.',
      totalLabel: 'modelos',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: child,
    );
  }
}
