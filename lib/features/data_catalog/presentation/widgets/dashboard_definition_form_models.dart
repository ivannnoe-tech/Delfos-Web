import 'dart:convert';

import '../../../../core/security/sensitive_values.dart';
import '../../domain/dashboard_definition.dart';

const dashboardDefinitionStatuses = ['active', 'inactive', 'draft', 'archived'];
const dashboardDefinitionVisibilities = ['private', 'tenant', 'public'];
const dashboardDefinitionLayoutTypes = ['grid', 'tabs', 'list', 'custom'];
const dashboardDefinitionLayoutGaps = ['none', 'sm', 'md', 'lg'];
const dashboardDefinitionLayoutDensities = [
  'compact',
  'comfortable',
  'spacious',
];
const dashboardDefinitionWidgetTypes = [
  'metric_card',
  'chart',
  'table',
  'text',
  'filter',
  'custom',
];
const dashboardDefinitionWidgetPresets = [
  'kpi',
  'chart',
  'table',
  'ranking',
  'text_info',
];
const dashboardDefinitionChartTypes = [
  'line',
  'bar',
  'area',
  'pie',
  'donut',
  'scatter',
  'stacked_bar',
  'table',
  'number',
  'custom',
];
const dashboardDefinitionFilterOperators = [
  'eq',
  'neq',
  'gt',
  'gte',
  'lt',
  'lte',
  'in',
  'not_in',
  'contains',
  'between',
  'date_range',
];

String dashboardDefinitionWidgetPresetLabel(String preset) {
  return switch (preset) {
    'kpi' => 'KPI',
    'chart' => 'Chart',
    'table' => 'Table',
    'ranking' => 'Ranking',
    'text_info' => 'Text/Info',
    _ => preset,
  };
}

String dashboardDefinitionWidgetTypeForPreset(String preset) {
  return switch (preset) {
    'kpi' => 'metric_card',
    'table' => 'table',
    'text_info' => 'text',
    'ranking' => 'chart',
    'chart' => 'chart',
    _ => 'custom',
  };
}

class DashboardDefinitionFormResult {
  const DashboardDefinitionFormResult({
    required this.dashboardKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.layout,
    required this.sections,
    required this.widgets,
    required this.filters,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
  });

  final String dashboardKey;
  final String name;
  final String? description;
  final String status;
  final String visibility;
  final Map<String, Object?> layout;
  final List<Map<String, Object?>> sections;
  final List<Map<String, Object?>> widgets;
  final List<Map<String, Object?>> filters;
  final List<String> tags;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;

  DashboardDefinitionDraft toDraft(String tenantId) {
    return DashboardDefinitionDraft(
      tenantId: tenantId,
      dashboardKey: dashboardKey,
      name: name,
      description: description,
      status: status,
      visibility: visibility,
      layout: layout,
      sections: sections,
      widgets: widgets,
      filters: filters,
      tags: tags,
      metadata: metadata,
      settings: settings,
    );
  }

  DashboardDefinitionUpdate toUpdate() {
    return DashboardDefinitionUpdate(
      dashboardKey: dashboardKey,
      name: name,
      description: description,
      status: status,
      visibility: visibility,
      layout: layout,
      sections: sections,
      widgets: widgets,
      filters: filters,
      tags: tags,
      metadata: metadata,
      settings: settings,
    );
  }
}

String prettyDashboardDefinitionJson(Object? value) {
  return const JsonEncoder.withIndent('  ').convert(value);
}

List<Map<String, Object?>> safeDashboardDefinitionJsonList(
  List<Map<String, Object?>> values,
) {
  return values
      .map(sanitizeDeclarativeMetadata)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, Object?> safeDashboardDefinitionJsonMap(
  Map<String, Object?> value,
) {
  return sanitizeDeclarativeMetadata(value);
}

List<String> safeDashboardDefinitionTags(List<String> values) {
  return values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty && !looksSensitiveValue(value))
      .toList(growable: false);
}

String? requiredDashboardDefinitionText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return 'Informe este campo.';
  }
  if (looksSensitiveValue(normalized)) {
    return 'Nao informe valores sensiveis.';
  }
  return null;
}

String? optionalDashboardDefinitionSafeText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  if (looksSensitiveValue(normalized)) {
    return 'Nao informe valores sensiveis.';
  }
  return null;
}

String? validDashboardDefinitionStableKey(String? value) {
  final required = requiredDashboardDefinitionText(value);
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

String? validDashboardDefinitionOrder(String? value) {
  return _validIntRange(value, min: 0, max: 1000, required: true);
}

String? validDashboardDefinitionOptionalPosition(String? value) {
  return _validIntRange(value, min: 0, max: 1000, required: false);
}

String? validDashboardDefinitionOptionalSize(String? value) {
  return _validIntRange(value, min: 1, max: 24, required: false);
}

String? validDashboardDefinitionOptionalColumns(String? value) {
  return _validIntRange(value, min: 1, max: 24, required: false);
}

String? validDashboardDefinitionTags(String? value) {
  for (final item in dashboardDefinitionCsvValues(value ?? '')) {
    if (looksSensitiveValue(item)) {
      return 'Nao informe tags sensiveis.';
    }
    if (!RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(item)) {
      return 'Tag invalida: $item.';
    }
  }
  return null;
}

String? validDashboardDefinitionJsonArray(String? value) {
  try {
    parseDashboardDefinitionJsonArray(value ?? '');
    return null;
  } catch (_) {
    return 'Informe um JSON array valido.';
  }
}

String? validDashboardDefinitionJsonObject(String? value) {
  try {
    parseDashboardDefinitionJsonObject(value ?? '');
    return null;
  } catch (_) {
    return 'Informe um JSON object valido.';
  }
}

List<String> dashboardDefinitionCsvValues(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

List<Map<String, Object?>> parseDashboardDefinitionJsonArray(String value) {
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

Map<String, Object?> parseDashboardDefinitionJsonObject(String value) {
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

String? nullIfEmptyDashboardDefinitionText(String value) {
  final normalized = value.trim();
  return normalized.isEmpty ? null : normalized;
}

int? optionalDashboardDefinitionInt(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return null;
  }
  return int.parse(normalized);
}

String? _validIntRange(
  String? value, {
  required int min,
  required int max,
  required bool required,
}) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return required ? 'Informe este campo.' : null;
  }
  final parsed = int.tryParse(normalized);
  if (parsed == null || parsed < min || parsed > max) {
    return 'Informe um numero entre $min e $max.';
  }
  return null;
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
