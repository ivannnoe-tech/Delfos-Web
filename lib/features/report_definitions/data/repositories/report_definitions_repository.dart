import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../domain/report_definition.dart';
import '../clients/report_definitions_client.dart';
import '../mappers/report_definition_mappers.dart';

final reportDefinitionsClientProvider =
    Provider<ReportDefinitionsClient>((ref) {
  return ReportDefinitionsClient(ref.watch(apiClientProvider));
});

final reportDefinitionsRepositoryProvider =
    Provider<ReportDefinitionsRepository>((ref) {
  return ReportDefinitionsRepository(
    ref.watch(reportDefinitionsClientProvider),
  );
});

class ReportDefinitionsRepository {
  const ReportDefinitionsRepository(this._client);

  final ReportDefinitionsClient _client;

  Future<List<ReportDefinition>> fetchReportDefinitions({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchReportDefinitions(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ReportDefinition> fetchReportDefinitionById({
    required String tenantId,
    required String reportDefinitionId,
  }) async {
    try {
      final dto = await _client.fetchReportDefinitionById(
        tenantId: tenantId,
        reportDefinitionId: reportDefinitionId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ReportDefinition> createReportDefinition(
    ReportDefinitionDraft draft,
  ) async {
    try {
      final dto = await _client.createReportDefinition(
        data: _reportDefinitionDraftPayload(draft),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ReportDefinition> updateReportDefinition({
    required String tenantId,
    required String reportDefinitionId,
    required ReportDefinitionUpdate update,
  }) async {
    try {
      final dto = await _client.updateReportDefinition(
        tenantId: tenantId,
        reportDefinitionId: reportDefinitionId,
        data: _reportDefinitionUpdatePayload(update),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<void> archiveReportDefinition({
    required String tenantId,
    required String reportDefinitionId,
  }) async {
    try {
      await _client.archiveReportDefinition(
        tenantId: tenantId,
        reportDefinitionId: reportDefinitionId,
      );
    } catch (error) {
      throw mapDioError(error);
    }
  }
}

Map<String, Object?> _reportDefinitionDraftPayload(
  ReportDefinitionDraft draft,
) {
  return _withoutEmptyValues({
    'tenantId': draft.tenantId.trim(),
    'reportKey': _safeText(draft.reportKey),
    'name': _safeText(draft.name),
    'description': _safeOptionalText(draft.description),
    'status': draft.status.trim(),
    'visibility': draft.visibility.trim(),
    'queryDefinitionId': _safeOptionalText(draft.queryDefinitionId),
    'dashboardDefinitionId': _safeOptionalText(draft.dashboardDefinitionId),
    'layout': sanitizeDeclarativeMetadata(draft.layout),
    'sections': _safeDeclarativeList(draft.sections),
    'blocks': _safeDeclarativeList(draft.blocks),
    'filters': _safeDeclarativeList(draft.filters),
    'parameters': _safeDeclarativeList(draft.parameters),
    'exportOptions': sanitizeDeclarativeMetadata(draft.exportOptions),
    'tags': _safeTags(draft.tags),
    'metadata': sanitizeDeclarativeMetadata(draft.metadata),
    'settings': sanitizeDeclarativeMetadata(draft.settings),
  });
}

Map<String, Object?> _reportDefinitionUpdatePayload(
  ReportDefinitionUpdate update,
) {
  return _withoutEmptyValues({
    'reportKey': _safeOptionalText(update.reportKey),
    'name': _safeOptionalText(update.name),
    'description': _safeOptionalText(update.description),
    'status': update.status?.trim(),
    'visibility': update.visibility?.trim(),
    'queryDefinitionId': _safeOptionalText(update.queryDefinitionId),
    'dashboardDefinitionId': _safeOptionalText(update.dashboardDefinitionId),
    'layout': update.layout == null
        ? null
        : sanitizeDeclarativeMetadata(update.layout!),
    'sections':
        update.sections == null ? null : _safeDeclarativeList(update.sections!),
    'blocks':
        update.blocks == null ? null : _safeDeclarativeList(update.blocks!),
    'filters':
        update.filters == null ? null : _safeDeclarativeList(update.filters!),
    'parameters': update.parameters == null
        ? null
        : _safeDeclarativeList(update.parameters!),
    'exportOptions': update.exportOptions == null
        ? null
        : sanitizeDeclarativeMetadata(update.exportOptions!),
    'tags': update.tags == null ? null : _safeTags(update.tags!),
    'metadata': update.metadata == null
        ? null
        : sanitizeDeclarativeMetadata(update.metadata!),
    'settings': update.settings == null
        ? null
        : sanitizeDeclarativeMetadata(update.settings!),
  });
}

Map<String, Object?> _withoutEmptyValues(Map<String, Object?> values) {
  final result = <String, Object?>{};
  for (final entry in values.entries) {
    final value = entry.value;
    if (value == null) {
      continue;
    }
    if (value is String && value.trim().isEmpty) {
      continue;
    }
    if (value is Iterable && value.isEmpty) {
      continue;
    }
    if (value is Map && value.isEmpty) {
      continue;
    }
    result[entry.key] = value;
  }
  return result;
}

String _safeText(String value) => sanitizeDeclarativeText(value);

String? _safeOptionalText(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}

List<String> _safeTags(List<String> values) {
  final seen = <String>{};
  return values
      .map((value) => value.trim().toLowerCase())
      .where((value) => value.isNotEmpty && !looksSensitiveValue(value))
      .where(
        (value) => RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(value),
      )
      .where(seen.add)
      .take(20)
      .toList(growable: false);
}

List<Map<String, Object?>> _safeDeclarativeList(
  List<Map<String, Object?>> values,
) {
  return values
      .map(sanitizeDeclarativeMetadata)
      .where((value) => value.isNotEmpty)
      .toList(growable: false);
}
