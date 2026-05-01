const fieldMappingTargetTypes = [
  'string',
  'number',
  'integer',
  'boolean',
  'date',
  'datetime',
  'money',
  'percentage',
  'enum',
];

const fieldMappingTransforms = [
  'trim',
  'uppercase',
  'lowercase',
  'string_to_number',
  'string_to_date',
  'number_to_money',
];

const fieldMappingStatuses = ['active', 'inactive'];

class FieldMappingFormResult {
  const FieldMappingFormResult({
    required this.datasetKey,
    required this.sourcePath,
    required this.targetField,
    required this.targetType,
    required this.required,
    required this.status,
    this.connectionId,
    this.transform,
  });

  final String? connectionId;
  final String datasetKey;
  final String sourcePath;
  final String targetField;
  final String targetType;
  final bool required;
  final String? transform;
  final String status;
}
