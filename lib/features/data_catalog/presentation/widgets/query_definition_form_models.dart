import 'dart:convert';

import '../../../../core/security/sensitive_values.dart';
import '../../domain/query_definition.dart';

const queryDefinitionStatuses = ['active', 'inactive', 'draft', 'archived'];
const queryDefinitionTypes = [
  'table',
  'metric',
  'timeseries',
  'comparison',
  'custom',
];
const queryDefinitionGranularities = [
  'hour',
  'day',
  'week',
  'month',
  'quarter',
  'year',
];

class QueryDefinitionFormResult {
  const QueryDefinitionFormResult({
    required this.datasetId,
    required this.queryKey,
    required this.name,
    required this.status,
    required this.type,
    required this.metrics,
    required this.dimensions,
    required this.filters,
    required this.sorts,
    required this.allowedGranularities,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
    this.defaultLimit,
    this.timeField,
  });

  final String datasetId;
  final String queryKey;
  final String name;
  final String? description;
  final String status;
  final String type;
  final List<Map<String, Object?>> metrics;
  final List<Map<String, Object?>> dimensions;
  final List<Map<String, Object?>> filters;
  final List<Map<String, Object?>> sorts;
  final int? defaultLimit;
  final String? timeField;
  final List<String> allowedGranularities;
  final List<String> tags;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;

  QueryDefinitionDraft toDraft(String tenantId) {
    return QueryDefinitionDraft(
      tenantId: tenantId,
      datasetId: datasetId,
      queryKey: queryKey,
      name: name,
      description: description,
      status: status,
      type: type,
      metrics: metrics,
      dimensions: dimensions,
      filters: filters,
      sorts: sorts,
      defaultLimit: defaultLimit,
      timeField: timeField,
      allowedGranularities: allowedGranularities,
      tags: tags,
      metadata: metadata,
      settings: settings,
    );
  }

  QueryDefinitionUpdate toUpdate() {
    return QueryDefinitionUpdate(
      datasetId: datasetId,
      queryKey: queryKey,
      name: name,
      description: description,
      status: status,
      type: type,
      metrics: metrics,
      dimensions: dimensions,
      filters: filters,
      sorts: sorts,
      defaultLimit: defaultLimit,
      timeField: timeField,
      allowedGranularities: allowedGranularities,
      tags: tags,
      metadata: metadata,
      settings: settings,
    );
  }
}

String prettyQueryDefinitionJson(Object? value) {
  return const JsonEncoder.withIndent('  ').convert(value);
}

List<Map<String, Object?>> safeQueryDefinitionJsonList(
  List<Map<String, Object?>> values,
) {
  return values
      .map(sanitizeDeclarativeMetadata)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, Object?> safeQueryDefinitionJsonMap(Map<String, Object?> value) {
  return sanitizeDeclarativeMetadata(value);
}

List<String> safeQueryDefinitionTags(List<String> values) {
  return values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty && !looksSensitiveValue(value))
      .toList(growable: false);
}

String? requiredQueryDefinitionText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return 'Informe este campo.';
  }
  if (looksSensitiveValue(normalized)) {
    return 'Nao informe valores sensiveis.';
  }
  return null;
}

String? optionalQueryDefinitionSafeText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  if (looksSensitiveValue(normalized)) {
    return 'Nao informe valores sensiveis.';
  }
  return null;
}

String? validQueryDefinitionStableKey(String? value) {
  final required = requiredQueryDefinitionText(value);
  if (required != null) {
    return required;
  }
  if (!RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(value!.trim())) {
    return 'Use apenas minusculas, numeros, hifen e underscore.';
  }
  if (value.trim().length > 80) {
    return 'Use ate 80 caracteres.';
  }
  return null;
}

String? validQueryDefinitionDefaultLimit(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  final parsed = int.tryParse(normalized);
  if (parsed == null || parsed < 1 || parsed > 1000) {
    return 'Informe um numero entre 1 e 1000.';
  }
  return null;
}

String? validQueryDefinitionGranularities(String? value) {
  for (final item in queryDefinitionCsvValues(value ?? '')) {
    if (!queryDefinitionGranularities.contains(item)) {
      return 'Granularidade invalida: $item.';
    }
  }
  return null;
}

String? validQueryDefinitionTags(String? value) {
  for (final item in queryDefinitionCsvValues(value ?? '')) {
    if (looksSensitiveValue(item)) {
      return 'Nao informe tags sensiveis.';
    }
    if (!RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(item)) {
      return 'Tag invalida: $item.';
    }
  }
  return null;
}

String? validQueryDefinitionJsonArray(String? value) {
  try {
    parseQueryDefinitionJsonArray(value ?? '');
    return null;
  } catch (_) {
    return 'Informe um JSON array valido.';
  }
}

String? validQueryDefinitionJsonObject(String? value) {
  try {
    parseQueryDefinitionJsonObject(value ?? '');
    return null;
  } catch (_) {
    return 'Informe um JSON object valido.';
  }
}

List<String> queryDefinitionCsvValues(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

List<Map<String, Object?>> parseQueryDefinitionJsonArray(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return const [];
  }
  final decoded = jsonDecode(normalized);
  if (decoded is! List) {
    throw const FormatException('JSON array esperado.');
  }
  return decoded
      .whereType<Map>()
      .map(_normalizeMap)
      .map(sanitizeDeclarativeMetadata)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, Object?> parseQueryDefinitionJsonObject(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return const {};
  }
  final decoded = jsonDecode(normalized);
  if (decoded is! Map) {
    throw const FormatException('JSON object esperado.');
  }
  return sanitizeDeclarativeMetadata(_normalizeMap(decoded));
}

String? nullIfEmptyQueryDefinitionText(String value) {
  final normalized = value.trim();
  return normalized.isEmpty ? null : normalized;
}

Map<String, Object?> _normalizeMap(Map<Object?, Object?> values) {
  return {
    for (final entry in values.entries)
      entry.key.toString(): _normalizeValue(entry.value),
  };
}

Object? _normalizeValue(Object? value) {
  if (value is Map) {
    return _normalizeMap(value);
  }
  if (value is List) {
    return value.map(_normalizeValue).toList(growable: false);
  }
  return value;
}
