import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/query_definition.dart';
import 'dashboard_definition_filter_editor.dart';
import 'dashboard_definition_filter_state.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_query_summary.dart';
import 'dashboard_definition_form_sections.dart';
import 'dashboard_definition_form_widget_state.dart';
import 'dashboard_definition_form_widgets.dart';
import 'dashboard_definition_grid_preview.dart';

class DashboardDefinitionFormDrawer extends ConsumerStatefulWidget {
  const DashboardDefinitionFormDrawer({
    required this.title,
    required this.submitLabel,
    required this.queries,
    this.initialDefinition,
    super.key,
  });

  final String title;
  final String submitLabel;
  final List<QueryDefinition> queries;
  final DashboardDefinition? initialDefinition;

  static Future<DashboardDefinitionFormResult?> show(
    BuildContext outerContext, {
    required String title,
    required String submitLabel,
    required List<QueryDefinition> queries,
    DashboardDefinition? initialDefinition,
  }) {
    return showGeneralDialog<DashboardDefinitionFormResult>(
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
          child: DashboardDefinitionFormDrawer(
            title: title,
            submitLabel: submitLabel,
            queries: queries,
            initialDefinition: initialDefinition,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<DashboardDefinitionFormDrawer> createState() =>
      _DashboardDefinitionFormDrawerState();
}

class _DashboardDefinitionFormDrawerState
    extends ConsumerState<DashboardDefinitionFormDrawer>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabController;

  late final TextEditingController _dashboardKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _layoutColumnsController;
  late final TextEditingController _tagsController;
  late final TextEditingController _metadataController;
  late final TextEditingController _settingsController;
  late String _status;
  late String _visibility;
  late String _layoutType;
  late String? _layoutGap;
  late String? _layoutDensity;
  late final List<DashboardSectionFormState> _sections;
  late final List<DashboardWidgetFormState> _widgets;
  late final List<DashboardFilterFormState> _filters;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    final definition = widget.initialDefinition;
    final layout = definition?.layout ?? const <String, Object?>{};
    _dashboardKeyController =
        TextEditingController(text: definition?.dashboardKey);
    _nameController = TextEditingController(text: definition?.name);
    _descriptionController =
        TextEditingController(text: definition?.description);
    _layoutColumnsController = TextEditingController(
      text: _readOptionalInt(layout, 'columns')?.toString(),
    );
    _tagsController = TextEditingController(
      text:
          safeDashboardDefinitionTags(definition?.tags ?? const []).join(', '),
    );
    _metadataController = TextEditingController(
      text: prettyDashboardDefinitionJson(
        safeDashboardDefinitionJsonMap(definition?.metadata ?? const {}),
      ),
    );
    _settingsController = TextEditingController(
      text: prettyDashboardDefinitionJson(
        safeDashboardDefinitionJsonMap(definition?.settings ?? const {}),
      ),
    );
    _status = pickDashboardDefinitionValue(
      dashboardDefinitionStatuses,
      definition?.status,
      dashboardDefinitionStatuses.first,
    );
    _visibility = pickDashboardDefinitionValue(
      dashboardDefinitionVisibilities,
      definition?.visibility,
      'tenant',
    );
    _layoutType = pickDashboardDefinitionValue(
      dashboardDefinitionLayoutTypes,
      _readOptionalString(layout, 'type'),
      'grid',
    );
    _layoutGap = pickNullableDashboardDefinitionValue(
      dashboardDefinitionLayoutGaps,
      _readOptionalString(layout, 'gap'),
    );
    _layoutDensity = pickNullableDashboardDefinitionValue(
      dashboardDefinitionLayoutDensities,
      _readOptionalString(layout, 'density'),
    );
    _sections = (definition?.sections ?? const [])
        .map(DashboardSectionFormState.fromMap)
        .toList(growable: true);
    _widgets = (definition?.widgets ?? const [])
        .map(DashboardWidgetFormState.fromMap)
        .toList(growable: true);
    _filters = safeDashboardDefinitionJsonList(
      definition?.filters ?? const [],
    )
        .whereType<Map<String, Object?>>()
        .map(DashboardFilterFormState.fromMap)
        .toList(growable: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _dashboardKeyController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _layoutColumnsController.dispose();
    _tagsController.dispose();
    _metadataController.dispose();
    _settingsController.dispose();
    for (final section in _sections) {
      section.dispose();
    }
    for (final w in _widgets) {
      w.dispose();
    }
    for (final f in _filters) {
      f.dispose();
    }
    super.dispose();
  }

  static const _tabs = [
    Tab(text: 'Identidade'),
    Tab(text: 'Layout'),
    Tab(text: 'Widgets'),
    Tab(text: 'Filtros'),
    Tab(text: 'Config'),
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
                                  'Definicao declarativa — preview demonstrativo.',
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
                          _buildIdentityTab(),
                          _buildLayoutTab(),
                          _buildWidgetsTab(),
                          _buildFiltersTab(),
                          _buildConfigTab(),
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

  Widget _buildIdentityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DashboardDefinitionScopeNotice(),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'Identidade',
            description:
                'Campos estaveis usados para catalogo, permissoes e referencia futura.',
            children: [
              TextFormField(
                controller: _dashboardKeyController,
                decoration: const InputDecoration(
                  labelText: 'Dashboard key',
                  helperText: 'Chave estavel, ex: sales_dashboard.',
                ),
                validator: validDashboardDefinitionStableKey,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: requiredDashboardDefinitionText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descricao'),
                maxLines: 2,
                validator: optionalDashboardDefinitionSafeText,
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
                      values: dashboardDefinitionStatuses,
                      onChanged: (v) => setState(() => _status = v),
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Visibilidade',
                      value: _visibility,
                      values: dashboardDefinitionVisibilities,
                      onChanged: (v) => setState(() => _visibility = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags',
                  helperText:
                      'Chaves estaveis separadas por virgula; tags sensiveis sao omitidas.',
                ),
                validator: validDashboardDefinitionTags,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLayoutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardDefinitionFormBlock(
            title: 'Layout',
            description:
                'Configuracao declarativa de grade. Nao representa runtime real.',
            children: [
              Wrap(
                spacing: DelfosSpacing.md,
                runSpacing: DelfosSpacing.sm,
                children: [
                  SizedBox(
                    width: 190,
                    child: DashboardDefinitionSelectField(
                      label: 'Tipo',
                      value: _layoutType,
                      values: dashboardDefinitionLayoutTypes,
                      onChanged: (v) => setState(() => _layoutType = v),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: _layoutColumnsController,
                      decoration:
                          const InputDecoration(labelText: 'Colunas'),
                      keyboardType: TextInputType.number,
                      validator: validDashboardDefinitionOptionalColumns,
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: DashboardDefinitionNullableSelectField(
                      label: 'Gap',
                      value: _layoutGap,
                      values: dashboardDefinitionLayoutGaps,
                      onChanged: (v) => setState(() => _layoutGap = v),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DashboardDefinitionNullableSelectField(
                      label: 'Densidade',
                      value: _layoutDensity,
                      values: dashboardDefinitionLayoutDensities,
                      onChanged: (v) => setState(() => _layoutDensity = v),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardSectionsEditor(
            sections: _sections,
            onAdd: () => setState(
              () => _sections
                  .add(DashboardSectionFormState.empty(_sections.length + 1)),
            ),
            onRemove: (s) => setState(() {
              s.dispose();
              _sections.remove(s);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWidgetsTab() {
    final columns = int.tryParse(
          _layoutColumnsController.text.trim(),
        ) ??
        12;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardGridPreview(
            widgets: _widgets,
            columns: columns,
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardWidgetsEditor(
            widgets: _widgets,
            sections: _sections,
            queries: widget.queries,
            onAdd: () => setState(
              () => _widgets
                  .add(DashboardWidgetFormState.empty(_widgets.length + 1)),
            ),
            onRemove: (w) => setState(() {
              w.dispose();
              _widgets.remove(w);
            }),
            onChanged: () => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: DashboardFilterListEditor(
        filters: _filters,
        onAdd: () => setState(
          () => _filters
              .add(DashboardFilterFormState.empty(_filters.length + 1)),
        ),
        onRemove: (f) => setState(() {
          f.dispose();
          _filters.remove(f);
        }),
        onChanged: () => setState(() {}),
      ),
    );
  }

  Widget _buildConfigTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardDefinitionFormBlock(
            title: 'JSON seguro',
            description:
                'Metadata e settings sao declarativos e sanitizados antes de persistir.',
            children: [
              DashboardDefinitionJsonField(
                controller: _metadataController,
                label: 'Metadata segura JSON',
                helper:
                    'Objeto declarativo. Chaves sensiveis serao omitidas.',
                validator: validDashboardDefinitionJsonObject,
              ),
              DashboardDefinitionJsonField(
                controller: _settingsController,
                label: 'Settings seguros JSON',
                helper: 'Objeto declarativo. Nao informe segredo.',
                validator: validDashboardDefinitionJsonObject,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      DashboardDefinitionFormResult(
        dashboardKey: _dashboardKeyController.text.trim(),
        name: _nameController.text.trim(),
        description: nullIfEmptyDashboardDefinitionText(
          _descriptionController.text,
        ),
        status: _status,
        visibility: _visibility,
        layout: _layoutPayload(),
        sections: _sections.map((s) => s.toPayload()).toList(),
        widgets: _widgets.map((w) => w.toPayload()).toList(),
        filters: _filters.map((f) => f.toPayload()).toList(),
        tags: safeDashboardDefinitionTags(
          dashboardDefinitionCsvValues(_tagsController.text),
        ),
        metadata: parseDashboardDefinitionJsonObject(_metadataController.text),
        settings: parseDashboardDefinitionJsonObject(_settingsController.text),
      ),
    );
  }

  Map<String, Object?> _layoutPayload() {
    return {
      'type': _layoutType,
      if (_layoutColumnsController.text.trim().isNotEmpty)
        'columns': int.parse(_layoutColumnsController.text.trim()),
      if (_layoutGap != null) 'gap': _layoutGap,
      if (_layoutDensity != null) 'density': _layoutDensity,
    };
  }
}

String? _readOptionalString(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is String && item.trim().isNotEmpty) {
    return item.trim();
  }
  return null;
}

int? _readOptionalInt(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is int) {
    return item;
  }
  if (item is num) {
    return item.toInt();
  }
  return null;
}
