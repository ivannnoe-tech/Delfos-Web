import 'package:flutter/material.dart';

/// Valid types for a query dimension.
const queryDimensionTypes = [
  'string',
  'number',
  'date',
  'boolean',
  'categorical',
  'geographic',
];

/// PT-BR label for a dimension type.
String queryDimensionTypeLabel(String value) => switch (value) {
      'string' => 'Texto',
      'number' => 'Numerico',
      'date' => 'Data',
      'boolean' => 'Booleano',
      'categorical' => 'Categorico',
      'geographic' => 'Geografico',
      _ => value,
    };

/// Form state for a single query dimension.
///
/// Parallel to [QueryMetricFormState] — holds mutable controller references
/// and converts to/from the API payload shape.
class QueryDimensionFormState {
  QueryDimensionFormState({
    required this.keyController,
    required this.labelController,
    required this.fieldController,
    required this.type,
  });

  /// Creates an empty dimension pre-filled with sensible defaults for the
  /// given [index] (zero-based).
  factory QueryDimensionFormState.empty(int index) {
    return QueryDimensionFormState(
      keyController: TextEditingController(text: 'dimensao_$index'),
      labelController: TextEditingController(),
      fieldController: TextEditingController(),
      type: 'string',
    );
  }

  /// Reconstructs state from a previously serialised payload map.
  factory QueryDimensionFormState.fromMap(Map<String, Object?> value) {
    return QueryDimensionFormState(
      keyController: TextEditingController(
        text: _readString(value, const ['key', 'dimensionKey', 'id']),
      ),
      labelController: TextEditingController(
        text: _readString(value, const ['label', 'name', 'title']),
      ),
      fieldController: TextEditingController(
        text: _readString(value, const ['field', 'fieldKey', 'fieldName']),
      ),
      type: _readType(value),
    );
  }

  final TextEditingController keyController;
  final TextEditingController labelController;
  final TextEditingController fieldController;
  String type;

  /// Serialises this dimension into the API-compatible map shape.
  Map<String, Object?> toPayload() {
    return {
      'key': keyController.text.trim(),
      'label': labelController.text.trim(),
      'field': fieldController.text.trim(),
      'type': type,
    };
  }

  void dispose() {
    keyController.dispose();
    labelController.dispose();
    fieldController.dispose();
  }
}

String _readString(Map<String, Object?> value, List<String> keys) {
  for (final key in keys) {
    final item = value[key];
    if (item is String && item.trim().isNotEmpty) {
      return item.trim();
    }
  }
  return '';
}

String _readType(Map<String, Object?> value) {
  final raw = value['type'];
  if (raw is String && queryDimensionTypes.contains(raw.trim())) {
    return raw.trim();
  }
  return 'string';
}
