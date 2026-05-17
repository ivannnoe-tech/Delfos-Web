import 'package:flutter/material.dart';

/// Valid operators for a declarative query filter.
const queryFilterOperators = [
  'eq',
  'ne',
  'gt',
  'lt',
  'gte',
  'lte',
  'in',
  'between',
  'contains',
];

/// Valid sort directions.
const querySortDirections = ['asc', 'desc'];

/// PT-BR label for a query filter operator.
String queryFilterOperatorLabel(String value) => switch (value) {
      'eq' => 'Igual',
      'ne' => 'Diferente',
      'gt' => 'Maior que',
      'lt' => 'Menor que',
      'gte' => 'Maior ou igual',
      'lte' => 'Menor ou igual',
      'in' => 'Contido em',
      'between' => 'Entre',
      'contains' => 'Contem',
      _ => value,
    };

/// Form state for a single declarative query filter.
///
/// Parallel to [QueryMetricFormState] — holds mutable controller references
/// and converts to/from the API payload shape.
class QueryFilterFormState {
  QueryFilterFormState({
    required this.keyController,
    required this.labelController,
    required this.fieldController,
    required this.operator,
    required this.required_,
  });

  /// Creates an empty filter pre-filled with sensible defaults for the given
  /// [index] (zero-based).
  factory QueryFilterFormState.empty(int index) {
    return QueryFilterFormState(
      keyController: TextEditingController(text: 'filtro_$index'),
      labelController: TextEditingController(),
      fieldController: TextEditingController(),
      operator: 'eq',
      required_: false,
    );
  }

  /// Reconstructs state from a previously serialised payload map.
  factory QueryFilterFormState.fromMap(Map<String, Object?> value) {
    return QueryFilterFormState(
      keyController: TextEditingController(
        text: _readString(value, const ['key', 'filterKey', 'id']),
      ),
      labelController: TextEditingController(
        text: _readString(value, const ['label', 'name', 'title']),
      ),
      fieldController: TextEditingController(
        text: _readString(value, const ['field', 'fieldKey', 'fieldName']),
      ),
      operator: _readOperator(value),
      required_: _readBool(value, 'required'),
    );
  }

  final TextEditingController keyController;
  final TextEditingController labelController;
  final TextEditingController fieldController;
  String operator;
  bool required_;

  /// Serialises this filter into the API-compatible map shape.
  Map<String, Object?> toPayload() {
    return {
      'key': keyController.text.trim(),
      'label': labelController.text.trim(),
      'field': fieldController.text.trim(),
      'operator': operator,
      'required': required_,
    };
  }

  void dispose() {
    keyController.dispose();
    labelController.dispose();
    fieldController.dispose();
  }
}

/// Form state for a single declarative query sort clause.
class QuerySortFormState {
  QuerySortFormState({
    required this.fieldController,
    required this.direction,
  });

  /// Creates an empty sort pre-filled with sensible defaults.
  factory QuerySortFormState.empty(int index) {
    return QuerySortFormState(
      fieldController: TextEditingController(),
      direction: 'asc',
    );
  }

  /// Reconstructs state from a previously serialised payload map.
  factory QuerySortFormState.fromMap(Map<String, Object?> value) {
    return QuerySortFormState(
      fieldController: TextEditingController(
        text: _readString(value, const ['field', 'fieldKey', 'fieldName']),
      ),
      direction: _readDirection(value),
    );
  }

  final TextEditingController fieldController;
  String direction;

  /// Serialises this sort into the API-compatible map shape.
  Map<String, Object?> toPayload() {
    return {
      'field': fieldController.text.trim(),
      'direction': direction,
    };
  }

  void dispose() {
    fieldController.dispose();
  }
}

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

String _readString(Map<String, Object?> value, List<String> keys) {
  for (final key in keys) {
    final item = value[key];
    if (item is String && item.trim().isNotEmpty) {
      return item.trim();
    }
  }
  return '';
}

String _readOperator(Map<String, Object?> value) {
  final raw = value['operator'];
  if (raw is String && queryFilterOperators.contains(raw.trim())) {
    return raw.trim();
  }
  return 'eq';
}

String _readDirection(Map<String, Object?> value) {
  final raw = value['direction'];
  if (raw is String && querySortDirections.contains(raw.trim())) {
    return raw.trim();
  }
  return 'asc';
}

bool _readBool(Map<String, Object?> value, String key) {
  final raw = value[key];
  if (raw is bool) {
    return raw;
  }
  return false;
}
