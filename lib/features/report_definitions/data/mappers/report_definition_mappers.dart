import '../../../../core/security/sensitive_values.dart';
import '../../domain/report_definition.dart';
import '../dto/report_definition_dto.dart';

extension ReportDefinitionDtoMapper on ReportDefinitionDto {
  ReportDefinition toDomain() {
    final safeSections = _safeMapList(sections);
    final safeBlocks = _safeMapList(blocks);
    final safeFilters = _safeMapList(filters);
    final safeParameters = _safeMapList(parameters);

    return ReportDefinition(
      id: id,
      tenantId: tenantId,
      reportKey: sanitizeDeclarativeText(reportKey),
      name: sanitizeDeclarativeText(name),
      description: _safeOptionalText(description),
      status: status,
      visibility: visibility,
      queryDefinitionId: _safeOptionalText(queryDefinitionId),
      dashboardDefinitionId: _safeOptionalText(dashboardDefinitionId),
      sectionCount: safeSections.length,
      blockCount: safeBlocks.length,
      filterCount: safeFilters.length,
      parameterCount: safeParameters.length,
      layout: sanitizeDeclarativeMetadata(layout),
      sections: safeSections,
      blocks: safeBlocks,
      filters: safeFilters,
      parameters: safeParameters,
      exportOptions: sanitizeDeclarativeMetadata(exportOptions),
      tags: _safeTags(tags),
      metadata: sanitizeDeclarativeMetadata(metadata),
      settings: sanitizeDeclarativeMetadata(settings),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

String? _safeOptionalText(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}

List<String> _safeTags(List<String> values) {
  return values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty && !looksSensitiveValue(value))
      .toList(growable: false);
}

List<Map<String, Object?>> _safeMapList(List<Map<String, Object?>> values) {
  return values
      .map(sanitizeDeclarativeMetadata)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}
