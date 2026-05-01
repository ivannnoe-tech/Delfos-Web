import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/field_mapping.dart';
import 'field_mapping_form_models.dart';
import 'field_mapping_form_validators.dart';

class FieldMappingFormDialog extends StatefulWidget {
  const FieldMappingFormDialog({
    required this.title,
    required this.submitLabel,
    this.initialMapping,
    super.key,
  });

  final String title;
  final String submitLabel;
  final FieldMapping? initialMapping;

  @override
  State<FieldMappingFormDialog> createState() => _FieldMappingFormDialogState();
}

class _FieldMappingFormDialogState extends State<FieldMappingFormDialog> {
  static const _noTransform = '__none__';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _connectionIdController;
  late final TextEditingController _datasetKeyController;
  late final TextEditingController _sourcePathController;
  late final TextEditingController _targetFieldController;
  late String _targetType;
  late String _transform;
  late String _status;
  late bool _required;

  @override
  void initState() {
    super.initState();
    final mapping = widget.initialMapping;
    _connectionIdController = TextEditingController(
      text: mapping?.connectionId,
    );
    _datasetKeyController = TextEditingController(text: mapping?.datasetKey);
    _sourcePathController = TextEditingController(text: mapping?.sourcePath);
    _targetFieldController = TextEditingController(text: mapping?.targetField);
    _targetType = fieldMappingTargetTypes.contains(mapping?.targetType)
        ? mapping!.targetType
        : fieldMappingTargetTypes.first;
    _transform = fieldMappingTransforms.contains(mapping?.transform)
        ? mapping!.transform!
        : _noTransform;
    _status = fieldMappingStatuses.contains(mapping?.status)
        ? mapping!.status
        : fieldMappingStatuses.first;
    _required = mapping?.required ?? false;
  }

  @override
  void dispose() {
    _connectionIdController.dispose();
    _datasetKeyController.dispose();
    _sourcePathController.dispose();
    _targetFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 580,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mapeamento declarativo. Discovery e validacao real de dados ficam para fases futuras.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: DelfosSpacing.md),
                TextFormField(
                  controller: _datasetKeyController,
                  decoration: const InputDecoration(labelText: 'Dataset key'),
                  validator: validDatasetKey,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _connectionIdController,
                  decoration: const InputDecoration(
                    labelText: 'Connection ID opcional',
                    helperText:
                        'ObjectId da connection declarativa, se houver.',
                  ),
                  validator: safeOptionalMongoId,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _sourcePathController,
                  decoration: const InputDecoration(
                    labelText: 'Campo/caminho de origem',
                    helperText: 'Ex: order.total. Nao informe valores reais.',
                  ),
                  validator: validSourcePath,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _targetFieldController,
                  decoration: const InputDecoration(
                    labelText: 'Campo logico Delfos',
                  ),
                  validator: validTargetField,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _targetType,
                  decoration: const InputDecoration(labelText: 'Tipo destino'),
                  items: [
                    for (final type in fieldMappingTargetTypes)
                      DropdownMenuItem(value: type, child: Text(type)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _targetType = value);
                    }
                  },
                ),
                const SizedBox(height: DelfosSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _transform,
                  decoration: const InputDecoration(
                    labelText: 'Transform declarativo',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: _noTransform,
                      child: Text('none'),
                    ),
                    for (final transform in fieldMappingTransforms)
                      DropdownMenuItem(
                        value: transform,
                        child: Text(transform),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _transform = value);
                    }
                  },
                ),
                const SizedBox(height: DelfosSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    for (final status in fieldMappingStatuses)
                      DropdownMenuItem(value: status, child: Text(status)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _status = value);
                    }
                  },
                ),
                const SizedBox(height: DelfosSpacing.sm),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _required,
                  onChanged: (value) => setState(() {
                    _required = value ?? false;
                  }),
                  title: const Text('Campo obrigatorio'),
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

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      FieldMappingFormResult(
        connectionId: _connectionIdController.text.trim().nullIfEmpty,
        datasetKey: _datasetKeyController.text.trim(),
        sourcePath: _sourcePathController.text.trim(),
        targetField: _targetFieldController.text.trim(),
        targetType: _targetType,
        required: _required,
        transform: _transform == _noTransform ? null : _transform,
        status: _status,
      ),
    );
  }
}

extension on String {
  String? get nullIfEmpty {
    final normalized = trim();
    return normalized.isEmpty ? null : normalized;
  }
}
