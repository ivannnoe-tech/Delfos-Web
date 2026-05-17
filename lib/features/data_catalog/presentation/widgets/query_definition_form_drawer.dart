import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';
import 'dashboard_definition_form_controls.dart';
import 'query_definition_dimension_editor.dart';
import 'query_definition_dimension_state.dart';
import 'query_definition_filter_sort_editor.dart';
import 'query_definition_filter_sort_state.dart';
import 'query_definition_form_dataset_summary.dart';
import 'query_definition_form_models.dart';
import 'query_definition_governance_badges.dart';
import 'query_definition_metric_editor.dart';
import 'query_definition_metric_state.dart';
import 'query_definition_summary_card.dart';
import 'query_definition_visualization_suggestion.dart';

class QueryDefinitionFormDrawer extends ConsumerStatefulWidget {
  const QueryDefinitionFormDrawer({
    required this.title,
    required this.submitLabel,
    required this.datasets,
    this.initialDefinition,
    super.key,
  });

  final String title;
  final String submitLabel;
  final List<Dataset> datasets;
  final QueryDefinition? initialDefinition;

  static Future<QueryDefinitionFormResult?> show(
    BuildContext outerContext, {
    required String title,
    required String submitLabel,
    required List<Dataset> datasets,
    QueryDefinition? initialDefinition,
  }) {
    return showGeneralDialog<QueryDefinitionFormResult>(
      context: outerContext,
      barrierDismissible: true,
      barrierLabel: 'Fechar painel',
      barrierColor: const Color(0x73000000),
      transitionDuration: DelfosDurations.normal,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: DelfosCurves.defaultCurve,
            ),
          ),
          child: child,
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: QueryDefinitionFormDrawer(
            title: title,
            submitLabel: submitLabel,
            datasets: datasets,
            initialDefinition: initialDefinition,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<QueryDefinitionFormDrawer> createState() =>
      _QueryDefinitionFormDrawerState();
}

class _QueryDefinitionFormDrawerState
    extends ConsumerState<QueryDefinitionFormDrawer>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabController;

  late final TextEditingController _queryKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _defaultLimitController;
  late final TextEditingController _timeFieldController;
  late final TextEditingController _granularitiesController;
  late final TextEditingController _tagsController;
  late final TextEditingController _metadataController;
  late final TextEditingController _settingsController;
  late String? _selectedDatasetId;
  late String _status;
  late String _type;
  late final List<QueryMetricFormState> _metrics;
  late final List<QueryDimensionFormState> _dimensions;
  late final List<QueryFilterFormState> _filters;
  late final List<QuerySortFormState> _sorts;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    final d = widget.initialDefinition;
    _selectedDatasetId = d?.datasetId ??
        (widget.datasets.length == 1 ? widget.datasets.first.id : null);
    _queryKeyController = TextEditingController(text: d?.queryKey);
    _nameController = TextEditingController(text: d?.name);
    _descriptionController = TextEditingController(text: d?.description);
    _defaultLimitController =
        TextEditingController(text: d?.defaultLimit?.toString());
    _timeFieldController = TextEditingController(text: d?.timeField);
    _granularitiesController =
        TextEditingController(text: d?.allowedGranularities.join(', '));
    _tagsController = TextEditingController(
      text: safeQueryDefinitionTags(d?.tags ?? const []).join(', '),
    );
    _metadataController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonMap(d?.metadata ?? const {}),
      ),
    );
    _settingsController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonMap(d?.settings ?? const {}),
      ),
    );
    _status = queryDefinitionStatuses.contains(d?.status)
        ? d!.status
        : queryDefinitionStatuses.first;
    _type = queryDefinitionTypes.contains(d?.type)
        ? d!.type
        : queryDefinitionTypes.first;
    _metrics = safeQueryDefinitionJsonList(d?.metrics ?? const [])
        .whereType<Map<String, Object?>>()
        .map(QueryMetricFormState.fromMap)
        .toList(growable: true);
    _dimensions = safeQueryDefinitionJsonList(d?.dimensions ?? const [])
        .whereType<Map<String, Object?>>()
        .map(QueryDimensionFormState.fromMap)
        .toList(growable: true);
    _filters = safeQueryDefinitionJsonList(d?.filters ?? const [])
        .whereType<Map<String, Object?>>()
        .map(QueryFilterFormState.fromMap)
        .toList(growable: true);
    _sorts = safeQueryDefinitionJsonList(d?.sorts ?? const [])
        .whereType<Map<String, Object?>>()
        .map(QuerySortFormState.fromMap)
        .toList(growable: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _queryKeyController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _defaultLimitController.dispose();
    _timeFieldController.dispose();
    _granularitiesController.dispose();
    _tagsController.dispose();
    _metadataController.dispose();
    _settingsController.dispose();
    for (final m in _metrics) {
      m.dispose();
    }
    for (final d in _dimensions) {
      d.dispose();
    }
    for (final f in _filters) {
      f.dispose();
    }
    for (final s in _sorts) {
      s.dispose();
    }
    super.dispose();
  }

  static const _tabs = [
    Tab(text: 'Análise'),
    Tab(text: 'Métricas'),
    Tab(text: 'Dimensões'),
    Tab(text: 'Filtros'),
    Tab(text: 'Resumo'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.95,
          ),
          child: SizedBox(
            width: 720,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DelfosSpacing.lg,
                        DelfosSpacing.lg,
                        DelfosSpacing.sm,
                        DelfosSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    widget.title,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                ),
                                const SizedBox(height: DelfosSpacing.xxs),
                                Text(
                                  'Definicao semantica de analise — sem execucao real.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Fechar',
                            icon: const Icon(Icons.close, size: 20),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      controller: _tabController,
                      tabs: _tabs,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAnalysisTab(),
                          _buildMetricsTab(),
                          _buildDimensionsTab(),
                          _buildFiltersTab(),
                          _buildSummaryTab(),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    Container(
                      color: DelfosShellColors.mutedSurface(theme.brightness),
                      padding: const EdgeInsets.symmetric(
                        horizontal: DelfosSpacing.lg,
                        vertical: DelfosSpacing.md,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          DelfosButton(
                            label: 'Cancelar',
                            onPressed: () => Navigator.of(context).pop(),
                            variant: DelfosButtonVariant.ghost,
                          ),
                          const SizedBox(width: DelfosSpacing.sm),
                          DelfosButton(
                            label: widget.submitLabel,
                            icon: Icons.check,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisTab() {
    final selectedDataset = _findDataset(_selectedDatasetId);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const QueryDefinitionScopeNotice(),
          const SizedBox(height: DelfosSpacing.md),
          QueryDefinitionDatasetSelector(
            datasets: widget.datasets,
            selectedDatasetId: _selectedDatasetId,
            onChanged: (v) => setState(() => _selectedDatasetId = v),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          QueryDefinitionDatasetReadinessSummary(dataset: selectedDataset),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'Identidade',
            description:
                'Campos estaveis usados para catalogo e referencia futura.',
            children: [
              TextFormField(
                controller: _queryKeyController,
                decoration: const InputDecoration(
                  labelText: 'Query key',
                  helperText: 'Chave estavel, ex: receita_mensal.',
                ),
                validator: validQueryDefinitionStableKey,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: requiredQueryDefinitionText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descricao'),
                maxLines: 2,
                validator: optionalQueryDefinitionSafeText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.md,
                runSpacing: DelfosSpacing.sm,
                children: [
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Status',
                      value: _status,
                      values: queryDefinitionStatuses,
                      onChanged: (v) => setState(() => _status = v),
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Tipo',
                      value: _type,
                      values: queryDefinitionTypes,
                      onChanged: (v) => setState(() => _type = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags',
                  helperText: 'Separadas por virgula.',
                ),
                validator: validQueryDefinitionTags,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: QueryMetricListEditor(
        metrics: _metrics,
        onAdd: () => setState(
          () => _metrics.add(QueryMetricFormState.empty(_metrics.length + 1)),
        ),
        onRemove: (m) => setState(() {
          m.dispose();
          _metrics.remove(m);
        }),
        onChanged: () => setState(() {}),
      ),
    );
  }

  Widget _buildDimensionsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: QueryDimensionListEditor(
        dimensions: _dimensions,
        onAdd: () => setState(
          () => _dimensions
              .add(QueryDimensionFormState.empty(_dimensions.length + 1)),
        ),
        onRemove: (d) => setState(() {
          d.dispose();
          _dimensions.remove(d);
        }),
        onChanged: () => setState(() {}),
      ),
    );
  }

  Widget _buildFiltersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QueryFilterListEditor(
            filters: _filters,
            onAdd: () => setState(
              () =>
                  _filters.add(QueryFilterFormState.empty(_filters.length + 1)),
            ),
            onRemove: (f) => setState(() {
              f.dispose();
              _filters.remove(f);
            }),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: DelfosSpacing.md),
          QuerySortListEditor(
            sorts: _sorts,
            onAdd: () => setState(
              () => _sorts.add(QuerySortFormState.empty(_sorts.length + 1)),
            ),
            onRemove: (s) => setState(() {
              s.dispose();
              _sorts.remove(s);
            }),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'Tempo e limites',
            description: 'Configuracao temporal e de volume.',
            children: [
              TextFormField(
                controller: _timeFieldController,
                decoration: const InputDecoration(
                  labelText: 'Campo temporal',
                  helperText: 'Nome logico; nao executa consulta real.',
                ),
                validator: optionalQueryDefinitionSafeText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _granularitiesController,
                decoration: const InputDecoration(
                  labelText: 'Granularidades',
                  helperText: 'Separadas por virgula (hour, day, week, month, year).',
                ),
                validator: validQueryDefinitionGranularities,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              SizedBox(
                width: 220,
                child: TextFormField(
                  controller: _defaultLimitController,
                  decoration: const InputDecoration(
                    labelText: 'Limite padrao',
                    helperText: 'Opcional, 1 a 1000.',
                  ),
                  keyboardType: TextInputType.number,
                  validator: validQueryDefinitionDefaultLimit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTab() {
    final selectedDataset = _findDataset(_selectedDatasetId);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QueryGovernanceBadges(status: _status),
          const SizedBox(height: DelfosSpacing.md),
          QueryDefinitionSummaryCard(
            queryKey: _queryKeyController.text.trim(),
            name: _nameController.text.trim(),
            datasetName: selectedDataset?.name,
            datasetKey: selectedDataset?.datasetKey,
            status: _status,
            type: _type,
            metricCount: _metrics.length,
            dimensionCount: _dimensions.length,
            filterCount: _filters.length,
            sortCount: _sorts.length,
            timeField: _timeFieldController.text.trim().isEmpty
                ? null
                : _timeFieldController.text.trim(),
            granularities:
                queryDefinitionCsvValues(_granularitiesController.text),
            hasDataset: selectedDataset != null,
          ),
          const SizedBox(height: DelfosSpacing.md),
          QueryVisualizationSuggestion(
            metricCount: _metrics.length,
            dimensionCount: _dimensions.length,
            hasTimeField: _timeFieldController.text.trim().isNotEmpty,
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'JSON seguro',
            description: 'Metadata e settings sanitizados.',
            children: [
              _JsonField(
                controller: _metadataController,
                label: 'Metadata segura JSON',
                helper: 'Objeto declarativo.',
                validator: validQueryDefinitionJsonObject,
              ),
              _JsonField(
                controller: _settingsController,
                label: 'Settings seguros JSON',
                helper: 'Nao informe segredo.',
                validator: validQueryDefinitionJsonObject,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Dataset? _findDataset(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    for (final ds in widget.datasets) {
      if (ds.id == id) return ds;
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      QueryDefinitionFormResult(
        datasetId: _selectedDatasetId!.trim(),
        queryKey: _queryKeyController.text.trim(),
        name: _nameController.text.trim(),
        description:
            nullIfEmptyQueryDefinitionText(_descriptionController.text),
        status: _status,
        type: _type,
        metrics: _metrics.map((m) => m.toPayload()).toList(),
        dimensions: _dimensions.map((d) => d.toPayload()).toList(),
        filters: _filters.map((f) => f.toPayload()).toList(),
        sorts: _sorts.map((s) => s.toPayload()).toList(),
        defaultLimit: _defaultLimitController.text.trim().isEmpty
            ? null
            : int.parse(_defaultLimitController.text.trim()),
        timeField:
            nullIfEmptyQueryDefinitionText(_timeFieldController.text),
        allowedGranularities:
            queryDefinitionCsvValues(_granularitiesController.text),
        tags: safeQueryDefinitionTags(
          queryDefinitionCsvValues(_tagsController.text),
        ),
        metadata:
            parseQueryDefinitionJsonObject(_metadataController.text),
        settings:
            parseQueryDefinitionJsonObject(_settingsController.text),
      ),
    );
  }
}

class _JsonField extends StatelessWidget {
  const _JsonField({
    required this.controller,
    required this.label,
    required this.helper,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String helper;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DelfosSpacing.sm),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, helperText: helper),
        maxLines: 4,
        validator: validator,
      ),
    );
  }
}
