import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../domain/field_mapping.dart';
import '../clients/field_mappings_client.dart';
import '../mappers/field_mapping_mappers.dart';

final fieldMappingsClientProvider = Provider<FieldMappingsClient>((ref) {
  return FieldMappingsClient(ref.watch(apiClientProvider));
});

final fieldMappingsRepositoryProvider =
    Provider<FieldMappingsRepository>((ref) {
  return FieldMappingsRepository(ref.watch(fieldMappingsClientProvider));
});

class FieldMappingsRepository {
  const FieldMappingsRepository(this._client);

  final FieldMappingsClient _client;

  Future<List<FieldMapping>> fetchFieldMappings({
    required String tenantId,
    String? datasetKey,
  }) async {
    try {
      final response = await _client.fetchFieldMappings(
        tenantId: tenantId,
        datasetKey: datasetKey,
      );
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<FieldMapping> createFieldMapping(FieldMappingDraft draft) async {
    try {
      final dto = await _client.createFieldMapping(_createBody(draft));
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<FieldMapping> updateFieldMapping({
    required String tenantId,
    required String id,
    required FieldMappingUpdate update,
  }) async {
    try {
      final dto = await _client.updateFieldMapping(
        tenantId: tenantId,
        id: id,
        body: _updateBody(update),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<FieldMapping> deactivateFieldMapping({
    required String tenantId,
    required String id,
  }) async {
    try {
      final dto = await _client.deactivateFieldMapping(
        tenantId: tenantId,
        id: id,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Map<String, Object?> _createBody(FieldMappingDraft draft) {
    return {
      'tenantId': draft.tenantId,
      if (draft.connectionId != null && draft.connectionId!.trim().isNotEmpty)
        'connectionId': draft.connectionId!.trim(),
      'datasetKey': draft.datasetKey,
      'sourcePath': draft.sourcePath,
      'targetField': draft.targetField,
      'targetType': draft.targetType,
      'required': draft.required,
      if (draft.transform != null && draft.transform!.trim().isNotEmpty)
        'transform': draft.transform,
      'status': draft.status,
    };
  }

  Map<String, Object?> _updateBody(FieldMappingUpdate update) {
    return {
      if (update.connectionId != null) 'connectionId': update.connectionId,
      if (update.datasetKey != null) 'datasetKey': update.datasetKey,
      if (update.sourcePath != null) 'sourcePath': update.sourcePath,
      if (update.targetField != null) 'targetField': update.targetField,
      if (update.targetType != null) 'targetType': update.targetType,
      if (update.required != null) 'required': update.required,
      if (update.transform != null) 'transform': update.transform,
      if (update.status != null) 'status': update.status,
    };
  }
}
