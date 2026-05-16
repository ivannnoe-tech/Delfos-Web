import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';
import 'query_definition_form_dataset_summary.dart';
import 'query_definition_form_models.dart';

class QueryDefinitionFormDialog extends ConsumerStatefulWidget {
  const QueryDefinitionFormDialog({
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

  @override
  ConsumerState<QueryDefinitionFormDialog> createState() =>
      _QueryDefinitionFormDialogState();
}

class _QueryDefinitionFormDialogState
    extends ConsumerState<QueryDefinitionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _queryKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _defaultLimitController;
  late final TextEditingController _timeFieldController;
  late final TextEditingController _granularitiesController;
  late final TextEditingController _tagsController;
  late final TextEditingController _metricsController;
  late final TextEditingController _dimensionsController;
  late final TextEditingController _filtersController;
  late final TextEditingController _sortsController;
  late final TextEditingController _metadataController;
  late final TextEditingController _settingsController;
  late String? _selectedDatasetId;
  late String _status;
  late String _type;

  @override
  void initState() {
    super.initState();
    final definition = widget.initialDefinition;
    _selectedDatasetId = definition?.datasetId ??
        (widget.datasets.length == 1 ? widget.datasets.first.id : null);
    _queryKeyController = TextEditingController(text: definition?.queryKey);
    _nameController = TextEditingController(text: definition?.name);
    _descriptionController =
        TextEditingController(text: definition?.description);
    _defaultLimitController = TextEditingController(
      text: definition?.defaultLimit?.toString(),
    );
    _timeFieldController = TextEditingController(text: definition?.timeField);
    _granularitiesController = TextEditingController(
      text: definition?.allowedGranularities.join(', '),
    );
    _tagsController = TextEditingController(
      text: safeQueryDefinitionTags(definition?.tags ?? const []).join(', '),
    );
    _metricsController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonList(definition?.metrics ?? const []),
      ),
    );
    _dimensionsController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonList(definition?.dimensions ?? const []),
      ),
    );
    _filtersController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonList(definition?.filters ?? const []),
      ),
    );
    _sortsController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonList(definition?.sorts ?? const []),
      ),
    );
    _metadataController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonMap(definition?.metadata ?? const {}),
      ),
    );
    _settingsController = TextEditingController(
      text: prettyQueryDefinitionJson(
        safeQueryDefinitionJsonMap(definition?.settings ?? const {}),
      ),
    );
    _status = queryDefinitionStatuses.contains(definition?.status)
        ? definition!.status
        : queryDefinitionStatuses.first;
    _type = queryDefinitionTypes.contains(definition?.type)
        ? definition!.type
        : queryDefinitionTypes.first;
  }

  @override
  void dispose() {
    _queryKeyController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _defaultLimitController.dispose();
    _timeFieldController.dispose();
    _granularitiesController.dispose();
    _tagsController.dispose();
    _metricsController.dispose();
    _dimensionsController.dispose();
    _filtersController.dispose();
    _sortsController.dispose();
    _metadataController.dispose();
    _settingsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedDataset = _selectedDataset();

    return DelfosModal(
      title: widget.title,
      subtitle: 'Definicao declarativa de query — sem execucao real.',
      maxWidth: 720,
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
            const QueryDefinitionScopeNotice(),
            const SizedBox(height: DelfosSpacing.md),
                QueryDefinitionDatasetSelector(
                  datasets: widget.datasets,
                  selectedDatasetId: _selectedDatasetId,
                  onChanged: (value) {
                    setState(() => _selectedDatasetId = value);
                  },
                ),
                const SizedBox(height: DelfosSpacing.sm),
                QueryDefinitionDatasetReadinessSummary(
                  dataset: selectedDataset,
                ),
                const SizedBox(height: DelfosSpacing.md),
                _QueryDefinitionFormBlock(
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
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _QueryDefinitionFormBlock(
                  title: 'Contrato declarativo',
                  description:
                      'Somente enums e campos previstos pela API foundation.',
                  children: [
                    Wrap(
                      spacing: DelfosSpacing.md,
                      runSpacing: DelfosSpacing.sm,
                      children: [
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: _status,
                            decoration:
                                const InputDecoration(labelText: 'Status'),
                            items: [
                              for (final status in queryDefinitionStatuses)
                                DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _status = value);
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: _type,
                            decoration:
                                const InputDecoration(labelText: 'Tipo'),
                            items: [
                              for (final type in queryDefinitionTypes)
                                DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _type = value);
                              }
                            },
                          ),
                        ),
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
                    const SizedBox(height: DelfosSpacing.sm),
                    TextFormField(
                      controller: _timeFieldController,
                      decoration: const InputDecoration(
                        labelText: 'Campo temporal opcional',
                        helperText:
                            'Nome logico do campo; nao executa consulta real.',
                      ),
                      validator: optionalQueryDefinitionSafeText,
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    TextFormField(
                      controller: _granularitiesController,
                      decoration: const InputDecoration(
                        labelText: 'Granularidades',
                        helperText: 'Valores separados por virgula.',
                      ),
                      validator: validQueryDefinitionGranularities,
                    ),
                    const SizedBox(height: DelfosSpacing.sm),
                    TextFormField(
                      controller: _tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Tags',
                        helperText:
                            'Chaves estaveis separadas por virgula; tags sensiveis sao omitidas.',
                      ),
                      validator: validQueryDefinitionTags,
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _QueryDefinitionFormBlock(
                  title: 'Campos e filtros',
                  description:
                      'JSON declarativo para execucao futura. Nao informe dados reais ou segredos.',
                  children: [
                    _JsonField(
                      controller: _metricsController,
                      label: 'Metricas declarativas JSON',
                      helper:
                          'Array de objetos: key, label, field, aggregation, format.',
                      validator: validQueryDefinitionJsonArray,
                    ),
                    _JsonField(
                      controller: _dimensionsController,
                      label: 'Dimensoes declarativas JSON',
                      helper: 'Array de objetos: key, label, field, type.',
                      validator: validQueryDefinitionJsonArray,
                    ),
                    _JsonField(
                      controller: _filtersController,
                      label: 'Filtros declarativos JSON',
                      helper: 'Array de objetos: key, label, field, operator.',
                      validator: validQueryDefinitionJsonArray,
                    ),
                    _JsonField(
                      controller: _sortsController,
                      label: 'Ordenacao declarativa JSON',
                      helper: 'Array de objetos: field, direction.',
                      validator: validQueryDefinitionJsonArray,
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.md),
                _QueryDefinitionFormBlock(
                  title: 'JSON seguro',
                  description:
                      'Metadata e settings sao sanitizados antes de persistir.',
                  children: [
                    _JsonField(
                      controller: _metadataController,
                      label: 'Metadata segura JSON',
                      helper:
                          'Objeto declarativo. Chaves sensiveis serao omitidas.',
                      validator: validQueryDefinitionJsonObject,
                    ),
                    _JsonField(
                      controller: _settingsController,
                      label: 'Settings seguros JSON',
                      helper: 'Objeto declarativo. Nao informe segredo.',
                      validator: validQueryDefinitionJsonObject,
                    ),
                  ],
                ),
          ],
        ),
      ),
    );
  }

  Dataset? _selectedDataset() {
    final id = _selectedDatasetId;
    if (id == null || id.trim().isEmpty) {
      return null;
    }

    for (final dataset in widget.datasets) {
      if (dataset.id == id) {
        return dataset;
      }
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      QueryDefinitionFormResult(
        datasetId: _selectedDatasetId!.trim(),
        queryKey: _queryKeyController.text.trim(),
        name: _nameController.text.trim(),
        description: nullIfEmptyQueryDefinitionText(
          _descriptionController.text,
        ),
        status: _status,
        type: _type,
        metrics: parseQueryDefinitionJsonArray(_metricsController.text),
        dimensions: parseQueryDefinitionJsonArray(_dimensionsController.text),
        filters: parseQueryDefinitionJsonArray(_filtersController.text),
        sorts: parseQueryDefinitionJsonArray(_sortsController.text),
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

/// Builder section surface aligned with the canonical reference `.card`
/// (`docs/visual-reference/delfos-app.html`: `.card`, `.card-head`,
/// `.card-body`): hairline-bordered surface, a divided header carrying the
/// section title plus a muted sub line, and a padded body.
class _QueryDefinitionFormBlock extends StatelessWidget {
  const _QueryDefinitionFormBlock({
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: DelfosSpacing.md,
              vertical: DelfosSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: DelfosShellColors.mutedSurface(theme.brightness),
              border: Border(
                bottom: BorderSide(color: colors.outlineVariant),
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(DelfosRadius.md),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(DelfosSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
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
