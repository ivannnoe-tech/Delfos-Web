import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../domain/semantic_model.dart';
import '../clients/semantic_models_client.dart';
import '../mappers/semantic_model_mappers.dart';

final semanticModelsClientProvider = Provider<SemanticModelsClient>((ref) {
  return SemanticModelsClient(ref.watch(apiClientProvider));
});

final semanticModelsRepositoryProvider =
    Provider<SemanticModelsRepository>((ref) {
  return SemanticModelsRepository(ref.watch(semanticModelsClientProvider));
});

class SemanticModelsRepository {
  const SemanticModelsRepository(this._client);

  final SemanticModelsClient _client;

  Future<List<SemanticModel>> fetchSemanticModels({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchSemanticModels(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<SemanticModel> createSemanticModel(SemanticModelDraft draft) async {
    try {
      final dto = await _client.createSemanticModel(
        data: _draftPayload(draft),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<SemanticModel> updateSemanticModel({
    required String tenantId,
    required String semanticModelId,
    required SemanticModelUpdate update,
  }) async {
    try {
      final dto = await _client.updateSemanticModel(
        tenantId: tenantId,
        semanticModelId: semanticModelId,
        data: _updatePayload(update),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<void> archiveSemanticModel({
    required String tenantId,
    required String semanticModelId,
  }) async {
    try {
      await _client.archiveSemanticModel(
        tenantId: tenantId,
        semanticModelId: semanticModelId,
      );
    } catch (error) {
      throw mapDioError(error);
    }
  }
}

Map<String, Object?> _draftPayload(SemanticModelDraft draft) {
  return _withoutEmptyValues({
    'tenantId': draft.tenantId.trim(),
    'modelKey': sanitizeDeclarativeText(draft.modelKey),
    'name': sanitizeDeclarativeText(draft.name),
    'description': _safeOptionalText(draft.description),
    'status': draft.status.trim(),
    'datasetKeys': _safeKeys(draft.datasetKeys),
    'owner': _safeOptionalText(draft.owner),
    'steward': _safeOptionalText(draft.steward),
    'certificationOwner': _safeOptionalText(draft.certificationOwner),
    'tags': _safeKeys(draft.tags),
    'measures': draft.measures,
    'dimensions': draft.dimensions,
    'glossaryTerms': draft.glossaryTerms,
    if (draft.quality != null) 'quality': draft.quality,
  });
}

/// Test-only accessor for the draft payload builder. Not used in production.
@visibleForTesting
Map<String, Object?> debugSemanticModelDraftPayload(SemanticModelDraft draft) =>
    _draftPayload(draft);

/// Test-only accessor for the update payload builder. Not used in production.
@visibleForTesting
Map<String, Object?> debugSemanticModelUpdatePayload(
  SemanticModelUpdate update,
) =>
    _updatePayload(update);

Map<String, Object?> _updatePayload(SemanticModelUpdate update) {
  final payload = _withoutEmptyValues({
    'modelKey': _safeOptionalText(update.modelKey),
    'name': _safeOptionalText(update.name),
    'description': _safeOptionalText(update.description),
    'status': update.status?.trim(),
    'datasetKeys':
        update.datasetKeys == null ? null : _safeKeys(update.datasetKeys!),
    'owner': _safeOptionalText(update.owner),
    'steward': _safeOptionalText(update.steward),
    'certificationOwner': _safeOptionalText(update.certificationOwner),
    'tags': update.tags == null ? null : _safeKeys(update.tags!),
  });
  // Nested arrays must be sent explicitly even when empty so the API can
  // clear stale items. They are only omitted when null (i.e. not touched).
  if (update.measures != null) payload['measures'] = update.measures;
  if (update.dimensions != null) payload['dimensions'] = update.dimensions;
  if (update.glossaryTerms != null) {
    payload['glossaryTerms'] = update.glossaryTerms;
  }
  if (update.quality != null) payload['quality'] = update.quality;
  return payload;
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
    result[entry.key] = value;
  }
  return result;
}

String? _safeOptionalText(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}

List<String> _safeKeys(List<String> values) {
  final seen = <String>{};
  return values
      .map((value) => value.trim().toLowerCase())
      .where((value) => value.isNotEmpty && !looksSensitiveValue(value))
      .where(
        (value) => RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(value),
      )
      .where(seen.add)
      .take(50)
      .toList(growable: false);
}
