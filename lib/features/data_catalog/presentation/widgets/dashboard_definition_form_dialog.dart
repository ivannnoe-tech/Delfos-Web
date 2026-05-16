import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/query_definition.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_query_summary.dart';
import 'dashboard_definition_form_sections.dart';
import 'dashboard_definition_form_widget_state.dart';
import 'dashboard_definition_form_widgets.dart';

class DashboardDefinitionFormDialog extends ConsumerStatefulWidget {
  const DashboardDefinitionFormDialog({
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

  @override
  ConsumerState<DashboardDefinitionFormDialog> createState() =>
      _DashboardDefinitionFormDialogState();
}

class _DashboardDefinitionFormDialogState
    extends ConsumerState<DashboardDefinitionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dashboardKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _layoutColumnsController;
  late final TextEditingController _tagsController;
  late final TextEditingController _filtersController;
  late final TextEditingController _metadataController;
  late final TextEditingController _settingsController;
  late String _status;
  late String _visibility;
  late String _layoutType;
  late String? _layoutGap;
  late String? _layoutDensity;
  late final List<DashboardSectionFormState> _sections;
  late final List<DashboardWidgetFormState> _widgets;

  @override
  void initState() {
    super.initState();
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
    _filtersController = TextEditingController(
      text: prettyDashboardDefinitionJson(
        safeDashboardDefinitionJsonList(definition?.filters ?? const []),
      ),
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
  }

  @override
  void dispose() {
    _dashboardKeyController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _layoutColumnsController.dispose();
    _tagsController.dispose();
    _filtersController.dispose();
    _metadataController.dispose();
    _settingsController.dispose();
    for (final section in _sections) {
      section.dispose();
    }
    for (final widget in _widgets) {
      widget.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DelfosModal(
      title: widget.title,
      subtitle: 'Definicao declarativa de dashboard — preview demonstrativo.',
      maxWidth: 840,
      onClose: () => Navigator.of(context).pop(),
      actions: [
        DelfosButton(
          label: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(),
          variant: DelfosButtonVariant.ghost,
        ),
        DelfosButton(
          label: widget.submitLabel,
          icon: Icons.check,
          onPressed: _submit,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DashboardDefinitionScopeNotice(),
            const SizedBox(height: DelfosSpacing.md),
                _IdentityFields(
                  dashboardKeyController: _dashboardKeyController,
                  nameController: _nameController,
                  descriptionController: _descriptionController,
                  status: _status,
                  visibility: _visibility,
                  onStatusChanged: (value) => setState(() => _status = value),
                  onVisibilityChanged: (value) =>
                      setState(() => _visibility = value),
                ),
                const SizedBox(height: DelfosSpacing.md),
                _LayoutFields(
                  type: _layoutType,
                  gap: _layoutGap,
                  density: _layoutDensity,
                  columnsController: _layoutColumnsController,
                  onTypeChanged: (value) => setState(() => _layoutType = value),
                  onGapChanged: (value) => setState(() => _layoutGap = value),
                  onDensityChanged: (value) =>
                      setState(() => _layoutDensity = value),
                ),
                const SizedBox(height: DelfosSpacing.md),
                DashboardSectionsEditor(
                  sections: _sections,
                  onAdd: _addSection,
                  onRemove: _removeSection,
                ),
                const SizedBox(height: DelfosSpacing.md),
                DashboardWidgetsEditor(
                  widgets: _widgets,
                  sections: _sections,
                  queries: widget.queries,
                  onAdd: _addWidget,
                  onRemove: _removeWidget,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: DelfosSpacing.md),
                DashboardDefinitionFormBlock(
                  title: 'Tags e JSON seguro',
                  description:
                      'Tags, filtros, metadata e settings sao declarativos e sanitizados antes de persistir.',
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(bottom: DelfosSpacing.sm),
                      child: TextFormField(
                        controller: _tagsController,
                        decoration: const InputDecoration(
                          labelText: 'Tags',
                          helperText:
                              'Chaves estaveis separadas por virgula; tags sensiveis sao omitidas.',
                        ),
                        validator: validDashboardDefinitionTags,
                      ),
                    ),
                    DashboardDefinitionJsonField(
                      controller: _filtersController,
                      label: 'Filtros globais JSON',
                      helper: 'Array de objetos: key, label, field, operator.',
                      validator: validDashboardDefinitionJsonArray,
                    ),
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
      ),
    );
  }

  void _addSection() {
    setState(() {
      _sections.add(DashboardSectionFormState.empty(_sections.length + 1));
    });
  }

  void _removeSection(DashboardSectionFormState section) {
    setState(() {
      section.dispose();
      _sections.remove(section);
    });
  }

  void _addWidget() {
    setState(() {
      _widgets.add(DashboardWidgetFormState.empty(_widgets.length + 1));
    });
  }

  void _removeWidget(DashboardWidgetFormState widget) {
    setState(() {
      widget.dispose();
      _widgets.remove(widget);
    });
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
        sections: _sections.map((section) => section.toPayload()).toList(),
        widgets: _widgets.map((widget) => widget.toPayload()).toList(),
        filters: parseDashboardDefinitionJsonArray(_filtersController.text),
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

class _IdentityFields extends StatelessWidget {
  const _IdentityFields({
    required this.dashboardKeyController,
    required this.nameController,
    required this.descriptionController,
    required this.status,
    required this.visibility,
    required this.onStatusChanged,
    required this.onVisibilityChanged,
  });

  final TextEditingController dashboardKeyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final String status;
  final String visibility;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String> onVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Identidade',
      description:
          'Campos estaveis usados para catalogo, permissoes e referencia futura.',
      children: [
        TextFormField(
          controller: dashboardKeyController,
          decoration: const InputDecoration(
            labelText: 'Dashboard key',
            helperText: 'Chave estavel, ex: sales_dashboard.',
          ),
          validator: validDashboardDefinitionStableKey,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        TextFormField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Nome'),
          validator: requiredDashboardDefinitionText,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        TextFormField(
          controller: descriptionController,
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
                value: status,
                values: dashboardDefinitionStatuses,
                onChanged: onStatusChanged,
              ),
            ),
            SizedBox(
              width: 220,
              child: DashboardDefinitionSelectField(
                label: 'Visibilidade',
                value: visibility,
                values: dashboardDefinitionVisibilities,
                onChanged: onVisibilityChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LayoutFields extends StatelessWidget {
  const _LayoutFields({
    required this.type,
    required this.gap,
    required this.density,
    required this.columnsController,
    required this.onTypeChanged,
    required this.onGapChanged,
    required this.onDensityChanged,
  });

  final String type;
  final String? gap;
  final String? density;
  final TextEditingController columnsController;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String?> onGapChanged;
  final ValueChanged<String?> onDensityChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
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
                value: type,
                values: dashboardDefinitionLayoutTypes,
                onChanged: onTypeChanged,
              ),
            ),
            SizedBox(
              width: 150,
              child: TextFormField(
                controller: columnsController,
                decoration: const InputDecoration(labelText: 'Colunas'),
                keyboardType: TextInputType.number,
                validator: validDashboardDefinitionOptionalColumns,
              ),
            ),
            SizedBox(
              width: 150,
              child: DashboardDefinitionNullableSelectField(
                label: 'Gap',
                value: gap,
                values: dashboardDefinitionLayoutGaps,
                onChanged: onGapChanged,
              ),
            ),
            SizedBox(
              width: 190,
              child: DashboardDefinitionNullableSelectField(
                label: 'Densidade',
                value: density,
                values: dashboardDefinitionLayoutDensities,
                onChanged: onDensityChanged,
              ),
            ),
          ],
        ),
      ],
    );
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
