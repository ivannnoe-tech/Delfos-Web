import 'dart:convert';

import '../../../../core/security/sensitive_values.dart';
import '../../domain/report_definition.dart';

const reportDefinitionStatuses = ['draft', 'active', 'archived'];
const reportDefinitionVisibilities = ['private', 'tenant'];
const reportDefinitionLayoutTypes = ['paged', 'sections', 'table', 'custom'];
const reportDefinitionLayoutDensities = [
  'compact',
  'comfortable',
  'spacious',
];
const reportDefinitionBlockTypes = [
  'text',
  'table',
  'chart',
  'metric',
  'dashboard_widget',
  'custom',
];
const reportDefinitionFilterOperators = [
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
const reportDefinitionParameterTypes = [
  'string',
  'number',
  'boolean',
  'date',
  'date_range',
  'select',
];

class ReportDefinitionFormResult {
  const ReportDefinitionFormResult({
    required this.reportKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.layout,
    required this.sections,
    required this.blocks,
    required this.filters,
    required this.parameters,
    required this.exportOptions,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
  });

  final String reportKey;
  final String name;
  final String? description;
  final String status;
  final String visibility;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final Map<String, Object?> layout;
  final List<Map<String, Object?>> sections;
  final List<Map<String, Object?>> blocks;
  final List<Map<String, Object?>> filters;
  final List<Map<String, Object?>> parameters;
  final Map<String, Object?> exportOptions;
  final List<String> tags;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;

  ReportDefinitionDraft toDraft(String tenantId) {
    return ReportDefinitionDraft(
      tenantId: tenantId,
      reportKey: reportKey,
      name: name,
      description: description,
      status: status,
      visibility: visibility,
      queryDefinitionId: queryDefinitionId,
      dashboardDefinitionId: dashboardDefinitionId,
      layout: layout,
      sections: sections,
      blocks: blocks,
      filters: filters,
      parameters: parameters,
      exportOptions: exportOptions,
      tags: tags,
      metadata: metadata,
      settings: settings,
    );
  }

  ReportDefinitionUpdate toUpdate() {
    return ReportDefinitionUpdate(
      reportKey: reportKey,
      name: name,
      description: description,
      status: status,
      visibility: visibility,
      queryDefinitionId: queryDefinitionId,
      dashboardDefinitionId: dashboardDefinitionId,
      layout: layout,
      sections: sections,
      blocks: blocks,
      filters: filters,
      parameters: parameters,
      exportOptions: exportOptions,
      tags: tags,
      metadata: metadata,
      settings: settings,
    );
  }
}

String prettyReportDefinitionJson(Object? value) {
  return const JsonEncoder.withIndent('  ').convert(value);
}

List<Map<String, Object?>> safeReportDefinitionJsonList(
  List<Map<String, Object?>> values,
) {
  return values
      .map(sanitizeDeclarativeMetadata)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, Object?> safeReportDefinitionJsonMap(
  Map<String, Object?> value,
) {
  return sanitizeDeclarativeMetadata(value);
}

List<String> safeReportDefinitionTags(List<String> values) {
  return values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty && !looksSensitiveValue(value))
      .toList(growable: false);
}

String? requiredReportDefinitionText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return 'Informe este campo.';
  }
  if (looksSensitiveValue(normalized)) {
    return 'Nao informe valores sensiveis.';
  }
  return null;
}

String? optionalReportDefinitionSafeText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  if (looksSensitiveValue(normalized)) {
    return 'Nao informe valores sensiveis.';
  }
  return null;
}

String? validReportDefinitionStableKey(String? value) {
  final required = requiredReportDefinitionText(value);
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

String? validReportDefinitionOptionalColumns(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  final parsed = int.tryParse(normalized);
  if (parsed == null || parsed < 1 || parsed > 24) {
    return 'Informe um numero entre 1 e 24.';
  }
  return null;
}

String? validReportDefinitionTags(String? value) {
  for (final item in reportDefinitionCsvValues(value ?? '')) {
    if (looksSensitiveValue(item)) {
      return 'Nao informe tags sensiveis.';
    }
    if (!RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(item)) {
      return 'Tag invalida: $item.';
    }
  }
  return null;
}

String? validReportDefinitionJsonArray(String? value) {
  try {
    parseReportDefinitionJsonArray(value ?? '');
    return null;
  } catch (_) {
    return 'Informe um JSON array valido.';
  }
}

String? validReportDefinitionJsonObject(String? value) {
  try {
    parseReportDefinitionJsonObject(value ?? '');
    return null;
  } catch (_) {
    return 'Informe um JSON object valido.';
  }
}

List<String> reportDefinitionCsvValues(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

List<Map<String, Object?>> parseReportDefinitionJsonArray(String value) {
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

Map<String, Object?> parseReportDefinitionJsonObject(String value) {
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

String? nullIfEmptyReportDefinitionText(String value) {
  final normalized = value.trim();
  return normalized.isEmpty ? null : normalized;
}

String? nullableReportDefinitionReference(String? value) {
  final normalized = value?.trim() ?? '';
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
