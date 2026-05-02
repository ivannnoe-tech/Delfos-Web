import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';
import '../../domain/query_preview_result.dart';
import '../clients/data_catalog_client.dart';
import '../mappers/data_catalog_mappers.dart';

final dataCatalogClientProvider = Provider<DataCatalogClient>((ref) {
  return DataCatalogClient(ref.watch(apiClientProvider));
});

final dataCatalogRepositoryProvider = Provider<DataCatalogRepository>((ref) {
  return DataCatalogRepository(ref.watch(dataCatalogClientProvider));
});

class DataCatalogRepository {
  const DataCatalogRepository(this._client);

  final DataCatalogClient _client;

  Future<List<Dataset>> fetchDatasets({required String tenantId}) async {
    try {
      final response = await _client.fetchDatasets(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Dataset> fetchDatasetById({
    required String tenantId,
    required String datasetId,
  }) async {
    try {
      final dto = await _client.fetchDatasetById(
        tenantId: tenantId,
        datasetId: datasetId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<List<QueryDefinition>> fetchQueryDefinitions({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchQueryDefinitions(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<QueryDefinition> fetchQueryDefinitionById({
    required String tenantId,
    required String queryDefinitionId,
  }) async {
    try {
      final dto = await _client.fetchQueryDefinitionById(
        tenantId: tenantId,
        queryDefinitionId: queryDefinitionId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<QueryDefinition> createQueryDefinition(
    QueryDefinitionDraft draft,
  ) async {
    try {
      final dto = await _client.createQueryDefinition(
        data: _queryDefinitionDraftPayload(draft),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<QueryDefinition> updateQueryDefinition({
    required String tenantId,
    required String queryDefinitionId,
    required QueryDefinitionUpdate update,
  }) async {
    try {
      final dto = await _client.updateQueryDefinition(
        tenantId: tenantId,
        queryDefinitionId: queryDefinitionId,
        data: _queryDefinitionUpdatePayload(update),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<void> archiveQueryDefinition({
    required String tenantId,
    required String queryDefinitionId,
  }) async {
    try {
      await _client.archiveQueryDefinition(
        tenantId: tenantId,
        queryDefinitionId: queryDefinitionId,
      );
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<List<DashboardDefinition>> fetchDashboardDefinitions({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchDashboardDefinitions(
        tenantId: tenantId,
      );
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<DashboardDefinition> createDashboardDefinition(
    DashboardDefinitionDraft draft,
  ) async {
    try {
      final dto = await _client.createDashboardDefinition(
        data: _dashboardDefinitionDraftPayload(draft),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<DashboardDefinition> updateDashboardDefinition({
    required String tenantId,
    required String dashboardDefinitionId,
    required DashboardDefinitionUpdate update,
  }) async {
    try {
      final dto = await _client.updateDashboardDefinition(
        tenantId: tenantId,
        dashboardDefinitionId: dashboardDefinitionId,
        data: _dashboardDefinitionUpdatePayload(update),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<void> archiveDashboardDefinition({
    required String tenantId,
    required String dashboardDefinitionId,
  }) async {
    try {
      await _client.archiveDashboardDefinition(
        tenantId: tenantId,
        dashboardDefinitionId: dashboardDefinitionId,
      );
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<QueryPreviewResult> previewQuery({
    required String tenantId,
    required String queryDefinitionId,
    int? rowLimit,
  }) async {
    try {
      final dto = await _client.fetchQueryPreview(
        tenantId: tenantId,
        queryDefinitionId: queryDefinitionId,
        rowLimit: rowLimit,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<DashboardPreviewResult> previewDashboard({
    required String tenantId,
    required String dashboardDefinitionId,
    int? rowLimitPerWidget,
  }) async {
    try {
      final dto = await _client.fetchDashboardPreview(
        tenantId: tenantId,
        dashboardDefinitionId: dashboardDefinitionId,
        rowLimitPerWidget: rowLimitPerWidget,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }
}

Map<String, Object?> _queryDefinitionDraftPayload(QueryDefinitionDraft draft) {
  return _withoutEmptyValues({
    'tenantId': draft.tenantId.trim(),
    'datasetId': draft.datasetId.trim(),
    'queryKey': _safeText(draft.queryKey),
    'name': _safeText(draft.name),
    'description': _safeOptionalText(draft.description),
    'status': draft.status.trim(),
    'type': draft.type.trim(),
    'metrics': _safeDeclarativeList(draft.metrics),
    'dimensions': _safeDeclarativeList(draft.dimensions),
    'filters': _safeDeclarativeList(draft.filters),
    'sorts': _safeDeclarativeList(draft.sorts),
    'defaultLimit': draft.defaultLimit,
    'timeField': _safeOptionalText(draft.timeField),
    'allowedGranularities': _safeStrings(draft.allowedGranularities),
    'tags': _safeTags(draft.tags),
    'metadata': sanitizeDeclarativeMetadata(draft.metadata),
    'settings': sanitizeDeclarativeMetadata(draft.settings),
  });
}

Map<String, Object?> _queryDefinitionUpdatePayload(
  QueryDefinitionUpdate update,
) {
  return _withoutEmptyValues({
    'datasetId': update.datasetId?.trim(),
    'queryKey': _safeOptionalText(update.queryKey),
    'name': _safeOptionalText(update.name),
    'description': _safeOptionalText(update.description),
    'status': update.status?.trim(),
    'type': update.type?.trim(),
    'metrics':
        update.metrics == null ? null : _safeDeclarativeList(update.metrics!),
    'dimensions': update.dimensions == null
        ? null
        : _safeDeclarativeList(update.dimensions!),
    'filters':
        update.filters == null ? null : _safeDeclarativeList(update.filters!),
    'sorts': update.sorts == null ? null : _safeDeclarativeList(update.sorts!),
    'defaultLimit': update.defaultLimit,
    'timeField': _safeOptionalText(update.timeField),
    'allowedGranularities': update.allowedGranularities == null
        ? null
        : _safeStrings(update.allowedGranularities!),
    'tags': update.tags == null ? null : _safeTags(update.tags!),
    'metadata': update.metadata == null
        ? null
        : sanitizeDeclarativeMetadata(update.metadata!),
    'settings': update.settings == null
        ? null
        : sanitizeDeclarativeMetadata(update.settings!),
  });
}

Map<String, Object?> _dashboardDefinitionDraftPayload(
  DashboardDefinitionDraft draft,
) {
  return _withoutEmptyValues({
    'tenantId': draft.tenantId.trim(),
    'dashboardKey': _safeText(draft.dashboardKey),
    'name': _safeText(draft.name),
    'description': _safeOptionalText(draft.description),
    'status': draft.status.trim(),
    'visibility': draft.visibility.trim(),
    'layout': sanitizeDeclarativeMetadata(draft.layout),
    'sections': _safeDeclarativeList(draft.sections),
    'widgets': _safeDeclarativeList(draft.widgets),
    'filters': _safeDeclarativeList(draft.filters),
    'tags': _safeTags(draft.tags),
    'metadata': sanitizeDeclarativeMetadata(draft.metadata),
    'settings': sanitizeDeclarativeMetadata(draft.settings),
  });
}

Map<String, Object?> _dashboardDefinitionUpdatePayload(
  DashboardDefinitionUpdate update,
) {
  return _withoutEmptyValues({
    'dashboardKey': _safeOptionalText(update.dashboardKey),
    'name': _safeOptionalText(update.name),
    'description': _safeOptionalText(update.description),
    'status': update.status?.trim(),
    'visibility': update.visibility?.trim(),
    'layout': update.layout == null
        ? null
        : sanitizeDeclarativeMetadata(update.layout!),
    'sections':
        update.sections == null ? null : _safeDeclarativeList(update.sections!),
    'widgets':
        update.widgets == null ? null : _safeDeclarativeList(update.widgets!),
    'filters':
        update.filters == null ? null : _safeDeclarativeList(update.filters!),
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

List<String> _safeStrings(List<String> values) {
  return values
      .map(sanitizeDeclarativeText)
      .where((value) => value.isNotEmpty && value != sensitiveValuePlaceholder)
      .toList(growable: false);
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
