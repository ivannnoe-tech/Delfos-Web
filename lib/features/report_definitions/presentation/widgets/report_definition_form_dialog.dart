import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../domain/report_definition.dart';
import 'report_definition_form_models.dart';

part 'report_definition_form_controls.dart';
part 'report_definition_form_helpers.dart';

class ReportDefinitionFormDialog extends ConsumerStatefulWidget {
  const ReportDefinitionFormDialog({
    required this.title,
    required this.submitLabel,
    required this.queries,
    required this.dashboards,
    this.initialDefinition,
    super.key,
  });

  final String title;
  final String submitLabel;
  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final ReportDefinition? initialDefinition;

  @override
  ConsumerState<ReportDefinitionFormDialog> createState() =>
      _ReportDefinitionFormDialogState();
}

class _ReportDefinitionFormDialogState
    extends ConsumerState<ReportDefinitionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reportKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _layoutColumnsController;
  late final TextEditingController _sectionsController;
  late final TextEditingController _blocksController;
  late final TextEditingController _filtersController;
  late final TextEditingController _parametersController;
  late final TextEditingController _exportOptionsController;
  late final TextEditingController _tagsController;
  late final TextEditingController _metadataController;
  late final TextEditingController _settingsController;
  late String _status;
  late String _visibility;
  late String _layoutType;
  late String? _layoutDensity;
  late String? _selectedQueryId;
  late String? _selectedDashboardId;

  @override
  void initState() {
    super.initState();
    final definition = widget.initialDefinition;
    final layout = definition?.layout ?? const <String, Object?>{};
    _reportKeyController = TextEditingController(text: definition?.reportKey);
    _nameController = TextEditingController(text: definition?.name);
    _descriptionController =
        TextEditingController(text: definition?.description);
    _layoutColumnsController = TextEditingController(
      text: _readOptionalInt(layout, 'columns')?.toString(),
    );
    _sectionsController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonList(definition?.sections ?? const []),
      ),
    );
    _blocksController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonList(definition?.blocks ?? const []),
      ),
    );
    _filtersController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonList(definition?.filters ?? const []),
      ),
    );
    _parametersController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonList(definition?.parameters ?? const []),
      ),
    );
    _exportOptionsController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonMap(definition?.exportOptions ?? const {}),
      ),
    );
    _tagsController = TextEditingController(
      text: safeReportDefinitionTags(definition?.tags ?? const []).join(', '),
    );
    _metadataController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonMap(definition?.metadata ?? const {}),
      ),
    );
    _settingsController = TextEditingController(
      text: prettyReportDefinitionJson(
        safeReportDefinitionJsonMap(definition?.settings ?? const {}),
      ),
    );
    _status = _pickValue(
      reportDefinitionStatuses,
      definition?.status,
      reportDefinitionStatuses.first,
    );
    _visibility = _pickValue(
      reportDefinitionVisibilities,
      definition?.visibility,
      'tenant',
    );
    _layoutType = _pickValue(
      reportDefinitionLayoutTypes,
      _readOptionalString(layout, 'type'),
      'paged',
    );
    _layoutDensity = _pickNullableValue(
      reportDefinitionLayoutDensities,
      _readOptionalString(layout, 'density'),
    );
    _selectedQueryId = _validReference(
      definition?.queryDefinitionId,
      widget.queries.map((query) => query.id),
    );
    _selectedDashboardId = _validReference(
      definition?.dashboardDefinitionId,
      widget.dashboards.map((dashboard) => dashboard.id),
    );
  }

  @override
  void dispose() {
    _reportKeyController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _layoutColumnsController.dispose();
    _sectionsController.dispose();
    _blocksController.dispose();
    _filtersController.dispose();
    _parametersController.dispose();
    _exportOptionsController.dispose();
    _tagsController.dispose();
    _metadataController.dispose();
    _settingsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dialogWidth = math.min(
      860.0,
      math.max(280.0, MediaQuery.sizeOf(context).width - 48),
    );
    final selectedQuery = _selectedQuery();
    final selectedDashboard = _selectedDashboard();

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ReportDefinitionScopeNotice(),
                const SizedBox(height: DelfosSpacing.md),
                _FormBlock(
                  title: 'Identidade',
                  description:
                      'Campos estaveis de catalogo e permissao administrativa.',
                  children: [
                    TextFormField(
                      controller: _reportKeyController,
                      decoration: const InputDecoration(
                        labelText: 'Report key',
                        helperText: 'Chave estavel, ex: sales_monthly_report.',
                      ),
                      validator: validReportDefinitionStableKey,
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nome'),
                      validator: requiredReportDefinitionText,
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: 'Descricao'),
                      maxLines: 2,
                      validator: optionalReportDefinitionSafeText,
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    Wrap(
                      spacing: DelfosSpacing.md,
                      runSpacing: DelfosSpacing.sm,
                      children: [
                        SizedBox(
                          width: 220,
                          child: _SelectField(
                            label: 'Status',
                            value: _status,
                            values: reportDefinitionStatuses,
                            onChanged: (value) =>
                                setState(() => _status = value),
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: _SelectField(
                            label: 'Visibilidade',
                            value: _visibility,
                            values: reportDefinitionVisibilities,
                            onChanged: (value) =>
                                setState(() => _visibility = value),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _FormBlock(
                  title: 'Origem declarativa',
                  description:
                      'Referencias opcionais. Nenhuma query ou dashboard real e executado.',
                  children: [
                    _NullableReferenceField(
                      label: 'Query definition opcional',
                      value: _selectedQueryId,
                      items: [
                        for (final query in widget.queries)
                          _ReferenceOption(
                            value: query.id,
                            label: '${query.name} (${query.queryKey})',
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _selectedQueryId = value),
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    _NullableReferenceField(
                      label: 'Dashboard definition opcional',
                      value: _selectedDashboardId,
                      items: [
                        for (final dashboard in widget.dashboards)
                          _ReferenceOption(
                            value: dashboard.id,
                            label:
                                '${dashboard.name} (${dashboard.dashboardKey})',
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _selectedDashboardId = value),
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    _DeclarativeSourceSummary(
                      query: selectedQuery,
                      dashboard: selectedDashboard,
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _FormBlock(
                  title: 'Estrutura do relatorio',
                  description:
                      'Layout, secoes e blocos sao declarativos e seguros.',
                  children: [
                    Wrap(
                      spacing: DelfosSpacing.md,
                      runSpacing: DelfosSpacing.sm,
                      children: [
                        SizedBox(
                          width: 210,
                          child: _SelectField(
                            label: 'Tipo de layout',
                            value: _layoutType,
                            values: reportDefinitionLayoutTypes,
                            onChanged: (value) =>
                                setState(() => _layoutType = value),
                          ),
                        ),
                        SizedBox(
                          width: 150,
                          child: TextFormField(
                            controller: _layoutColumnsController,
                            decoration:
                                const InputDecoration(labelText: 'Colunas'),
                            keyboardType: TextInputType.number,
                            validator: validReportDefinitionOptionalColumns,
                          ),
                        ),
                        SizedBox(
                          width: 210,
                          child: _NullableSelectField(
                            label: 'Densidade',
                            value: _layoutDensity,
                            values: reportDefinitionLayoutDensities,
                            onChanged: (value) =>
                                setState(() => _layoutDensity = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    _JsonField(
                      controller: _sectionsController,
                      label: 'Sections JSON',
                      helper: 'Array: key, title, description, order, layout.',
                      validator: validReportDefinitionJsonArray,
                    ),
                    _JsonField(
                      controller: _blocksController,
                      label: 'Blocks/widgets JSON',
                      helper:
                          'Array: key, title, type, sectionKey, order, options.',
                      validator: validReportDefinitionJsonArray,
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _FormBlock(
                  title: 'Parametros, filtros e exportacao declarativa',
                  description:
                      'Exportacao real sera fase futura. PDF/Excel/CSV ainda nao sao gerados.',
                  children: [
                    _JsonField(
                      controller: _filtersController,
                      label: 'Filters JSON',
                      helper: 'Array: key, label, field, operator, required.',
                      validator: validReportDefinitionJsonArray,
                    ),
                    _JsonField(
                      controller: _parametersController,
                      label: 'Parameters JSON',
                      helper: 'Array: key, label, type, required.',
                      validator: validReportDefinitionJsonArray,
                    ),
                    _JsonField(
                      controller: _exportOptionsController,
                      label: 'Export options JSON',
                      helper:
                          'Objeto declarativo. Nao gera PDF, Excel ou CSV real.',
                      validator: validReportDefinitionJsonObject,
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _FormBlock(
                  title: 'JSON seguro',
                  description:
                      'Tags, metadata e settings sao sanitizados antes de persistir.',
                  children: [
                    TextFormField(
                      controller: _tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Tags',
                        helperText:
                            'Chaves estaveis separadas por virgula; tags sensiveis sao omitidas.',
                      ),
                      validator: validReportDefinitionTags,
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    _JsonField(
                      controller: _metadataController,
                      label: 'Metadata segura JSON',
                      helper:
                          'Objeto declarativo. Chaves sensiveis serao omitidas.',
                      validator: validReportDefinitionJsonObject,
                    ),
                    _JsonField(
                      controller: _settingsController,
                      label: 'Settings seguros JSON',
                      helper: 'Objeto declarativo. Nao informe segredo.',
                      validator: validReportDefinitionJsonObject,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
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
    );
  }

  QueryDefinition? _selectedQuery() {
    final id = _selectedQueryId;
    if (id == null) {
      return null;
    }
    for (final query in widget.queries) {
      if (query.id == id) {
        return query;
      }
    }
    return null;
  }

  DashboardDefinition? _selectedDashboard() {
    final id = _selectedDashboardId;
    if (id == null) {
      return null;
    }
    for (final dashboard in widget.dashboards) {
      if (dashboard.id == id) {
        return dashboard;
      }
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ReportDefinitionFormResult(
        reportKey: _reportKeyController.text.trim(),
        name: _nameController.text.trim(),
        description: nullIfEmptyReportDefinitionText(
          _descriptionController.text,
        ),
        status: _status,
        visibility: _visibility,
        queryDefinitionId: nullableReportDefinitionReference(_selectedQueryId),
        dashboardDefinitionId:
            nullableReportDefinitionReference(_selectedDashboardId),
        layout: _layoutPayload(),
        sections: parseReportDefinitionJsonArray(_sectionsController.text),
        blocks: parseReportDefinitionJsonArray(_blocksController.text),
        filters: parseReportDefinitionJsonArray(_filtersController.text),
        parameters: parseReportDefinitionJsonArray(_parametersController.text),
        exportOptions: parseReportDefinitionJsonObject(
          _exportOptionsController.text,
        ),
        tags: safeReportDefinitionTags(
          reportDefinitionCsvValues(_tagsController.text),
        ),
        metadata: parseReportDefinitionJsonObject(_metadataController.text),
        settings: parseReportDefinitionJsonObject(_settingsController.text),
      ),
    );
  }

  Map<String, Object?> _layoutPayload() {
    return {
      'type': _layoutType,
      if (_layoutColumnsController.text.trim().isNotEmpty)
        'columns': int.parse(_layoutColumnsController.text.trim()),
      if (_layoutDensity != null) 'density': _layoutDensity,
    };
  }
}
