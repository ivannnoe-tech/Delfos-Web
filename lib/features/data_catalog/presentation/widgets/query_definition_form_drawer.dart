import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';
import 'query_definition_analysis_tab.dart';
import 'query_definition_dimension_editor.dart';
import 'query_definition_dimension_state.dart';
import 'query_definition_filter_sort_state.dart';
import 'query_definition_filters_tab.dart';
import 'query_definition_form_models.dart';
import 'query_definition_metric_editor.dart';
import 'query_definition_metric_state.dart';
import 'query_definition_summary_tab.dart';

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
      barrierColor: DelfosColors.scrim,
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
                                  'Definicao semantica de analise — sem '
                                  'execucao real.',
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
                          QueryDefinitionAnalysisTab(
                            datasets: widget.datasets,
                            selectedDatasetId: _selectedDatasetId,
                            onDatasetChanged: (v) =>
                                setState(() => _selectedDatasetId = v),
                            queryKeyController: _queryKeyController,
                            nameController: _nameController,
                            descriptionController: _descriptionController,
                            tagsController: _tagsController,
                            status: _status,
                            type: _type,
                            onStatusChanged: (v) => setState(() => _status = v),
                            onTypeChanged: (v) => setState(() => _type = v),
                          ),
                          _buildMetricsTab(),
                          _buildDimensionsTab(),
                          QueryDefinitionFiltersTab(
                            filters: _filters,
                            sorts: _sorts,
                            onAddFilter: () => setState(
                              () => _filters.add(
                                QueryFilterFormState.empty(
                                  _filters.length + 1,
                                ),
                              ),
                            ),
                            onRemoveFilter: (f) => setState(() {
                              f.dispose();
                              _filters.remove(f);
                            }),
                            onAddSort: () => setState(
                              () => _sorts.add(
                                QuerySortFormState.empty(_sorts.length + 1),
                              ),
                            ),
                            onRemoveSort: (s) => setState(() {
                              s.dispose();
                              _sorts.remove(s);
                            }),
                            onChanged: () => setState(() {}),
                            timeFieldController: _timeFieldController,
                            granularitiesController: _granularitiesController,
                            defaultLimitController: _defaultLimitController,
                          ),
                          QueryDefinitionSummaryTab(
                            status: _status,
                            type: _type,
                            datasets: widget.datasets,
                            selectedDatasetId: _selectedDatasetId,
                            queryKeyController: _queryKeyController,
                            nameController: _nameController,
                            timeFieldController: _timeFieldController,
                            granularitiesController: _granularitiesController,
                            metadataController: _metadataController,
                            settingsController: _settingsController,
                            metricCount: _metrics.length,
                            dimensionCount: _dimensions.length,
                            filterCount: _filters.length,
                            sortCount: _sorts.length,
                          ),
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
        timeField: nullIfEmptyQueryDefinitionText(_timeFieldController.text),
        allowedGranularities:
            queryDefinitionCsvValues(_granularitiesController.text),
        tags: safeQueryDefinitionTags(
          queryDefinitionCsvValues(_tagsController.text),
        ),
        metadata: parseQueryDefinitionJsonObject(_metadataController.text),
        settings: parseQueryDefinitionJsonObject(_settingsController.text),
      ),
    );
  }
}
