/// Declarative enum value lists for the semantic model editor. These mirror
/// the delfos-api enums exactly (semantic-model.schema.ts). Metadata-only —
/// no value here triggers computation, query or AI.
library;

const List<String> semanticModelStatuses = [
  'draft',
  'review',
  'verified',
  'certified',
  'deprecated',
  'archived',
];

const List<String> semanticMeasureAggregations = [
  'sum',
  'avg',
  'count',
  'min',
  'max',
  'calculated_future',
];

const List<String> semanticTypes = [
  'currency',
  'percentage',
  'date',
  'datetime',
  'customer',
  'product',
  'category',
  'city',
  'region',
  'status',
  'identifier',
  'email',
  'phone',
  'quantity',
  'score',
  'boolean',
  'url',
  'document',
  'unknown',
];

const List<String> semanticDimensionDomains = [
  'time',
  'geography',
  'customer',
  'product',
  'financial',
  'operational',
  'system',
  'custom',
];

const List<String> semanticCardinalityHints = [
  'low',
  'medium',
  'high',
  'unknown',
];

const List<String> semanticQualityLevels = ['weak', 'fair', 'good', 'strong'];
