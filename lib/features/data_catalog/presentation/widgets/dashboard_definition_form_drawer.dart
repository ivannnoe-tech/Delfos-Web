import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/query_definition.dart';
import 'dashboard_definition_config_tab.dart';
import 'dashboard_definition_filter_editor.dart';
import 'dashboard_definition_filter_state.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_sections.dart';
import 'dashboard_definition_form_widget_state.dart';
import 'dashboard_definition_identity_tab.dart';
import 'dashboard_definition_layout_tab.dart';
import 'dashboard_definition_widgets_tab.dart';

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
                                  'Definicao declarativa — preview '
                                  'demonstrativo.',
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
                          DashboardDefinitionIdentityTab(
                            dashboardKeyController: _dashboardKeyController,
                            nameController: _nameController,
                            descriptionController: _descriptionController,
                            tagsController: _tagsController,
                            status: _status,
                            visibility: _visibility,
                            onStatusChanged: (v) => setState(() => _status = v),
                            onVisibilityChanged: (v) =>
                                setState(() => _visibility = v),
                          ),
                          DashboardDefinitionLayoutTab(
                            layoutType: _layoutType,
                            layoutColumnsController: _layoutColumnsController,
                            layoutGap: _layoutGap,
                            layoutDensity: _layoutDensity,
                            onLayoutTypeChanged: (v) =>
                                setState(() => _layoutType = v),
                            onGapChanged: (v) => setState(() => _layoutGap = v),
                            onDensityChanged: (v) =>
                                setState(() => _layoutDensity = v),
                            sections: _sections,
                            onAddSection: () => setState(
                              () => _sections.add(
                                DashboardSectionFormState.empty(
                                  _sections.length + 1,
                                ),
                              ),
                            ),
                            onRemoveSection: (s) => setState(() {
                              s.dispose();
                              _sections.remove(s);
                            }),
                          ),
                          DashboardDefinitionWidgetsTab(
                            widgets: _widgets,
                            sections: _sections,
                            queries: widget.queries,
                            layoutColumnsController: _layoutColumnsController,
                            onAddWidget: () => setState(
                              () => _widgets.add(
                                DashboardWidgetFormState.empty(
                                  _widgets.length + 1,
                                ),
                              ),
                            ),
                            onRemoveWidget: (w) => setState(() {
                              w.dispose();
                              _widgets.remove(w);
                            }),
                            onChanged: () => setState(() {}),
                          ),
                          _buildFiltersTab(),
                          DashboardDefinitionConfigTab(
                            metadataController: _metadataController,
                            settingsController: _settingsController,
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

  Widget _buildFiltersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: DashboardFilterListEditor(
        filters: _filters,
        onAdd: () => setState(
          () =>
              _filters.add(DashboardFilterFormState.empty(_filters.length + 1)),
        ),
        onRemove: (f) => setState(() {
          f.dispose();
          _filters.remove(f);
        }),
        onChanged: () => setState(() {}),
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
