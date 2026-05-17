import 'package:flutter/material.dart';

/// Valid aggregation functions for a query metric.
const queryMetricAggregations = [
  'sum',
  'avg',
  'count',
  'min',
  'max',
  'count_distinct',
];

/// Display formats for a query metric value.
const queryMetricFormats = [
  'number',
  'currency_brl',
  'percentage',
  'decimal',
  'integer',
];

/// PT-BR label for a metric aggregation function.
String queryMetricAggregationLabel(String value) => switch (value) {
      'sum' => 'Soma',
      'avg' => 'Media',
      'count' => 'Contagem',
      'min' => 'Minimo',
      'max' => 'Maximo',
      'count_distinct' => 'Contagem distinta',
      _ => value,
    };

/// PT-BR label for a metric display format.
String queryMetricFormatLabel(String value) => switch (value) {
      'number' => 'Numero',
      'currency_brl' => 'Moeda (BRL)',
      'percentage' => 'Percentual',
      'decimal' => 'Decimal',
      'integer' => 'Inteiro',
      _ => value,
    };

/// Form state for a single query metric.
///
/// Parallel to [DashboardFilterFormState] — holds mutable controller
/// references and converts to/from the API payload shape.
class QueryMetricFormState {
  QueryMetricFormState({
    required this.keyController,
    required this.labelController,
    required this.fieldController,
    required this.aggregation,
    required this.format,
  });

  /// Creates an empty metric pre-filled with sensible defaults for the given
  /// [index] (zero-based).
  factory QueryMetricFormState.empty(int index) {
    return QueryMetricFormState(
      keyController: TextEditingController(text: 'metrica_$index'),
      labelController: TextEditingController(),
      fieldController: TextEditingController(),
      aggregation: 'sum',
      format: 'number',
    );
  }

  /// Reconstructs state from a previously serialised payload map.
  factory QueryMetricFormState.fromMap(Map<String, Object?> value) {
    return QueryMetricFormState(
      keyController: TextEditingController(
        text: _readString(value, const ['key', 'metricKey', 'id']),
      ),
      labelController: TextEditingController(
        text: _readString(value, const ['label', 'name', 'title']),
      ),
      fieldController: TextEditingController(
        text: _readString(value, const ['field', 'fieldKey', 'fieldName']),
      ),
      aggregation: _readEnum(value, 'aggregation', queryMetricAggregations),
      format: _readEnum(value, 'format', queryMetricFormats),
    );
  }

  final TextEditingController keyController;
  final TextEditingController labelController;
  final TextEditingController fieldController;
  String aggregation;
  String format;

  /// Serialises this metric into the API-compatible map shape.
  Map<String, Object?> toPayload() {
    return {
      'key': keyController.text.trim(),
      'label': labelController.text.trim(),
      'field': fieldController.text.trim(),
      'aggregation': aggregation,
      'format': format,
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

String _readEnum(
  Map<String, Object?> value,
  String key,
  List<String> allowed,
) {
  final raw = value[key];
  if (raw is String && allowed.contains(raw.trim())) {
    return raw.trim();
  }
  return allowed.first;
}
