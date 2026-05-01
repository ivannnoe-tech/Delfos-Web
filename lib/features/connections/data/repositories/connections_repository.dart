import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../domain/connection.dart';
import '../clients/connections_client.dart';
import '../mappers/connection_mappers.dart';

final connectionsClientProvider = Provider<ConnectionsClient>((ref) {
  return ConnectionsClient(ref.watch(apiClientProvider));
});

final connectionsRepositoryProvider = Provider<ConnectionsRepository>((ref) {
  return ConnectionsRepository(ref.watch(connectionsClientProvider));
});

class ConnectionsRepository {
  const ConnectionsRepository(this._client);

  final ConnectionsClient _client;

  Future<List<Connection>> fetchConnections({required String tenantId}) async {
    try {
      final response = await _client.fetchConnections(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Connection> createConnection(ConnectionDraft draft) async {
    try {
      final dto = await _client.createConnection(_createBody(draft));
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Connection> updateConnection({
    required String tenantId,
    required String id,
    required ConnectionSafeUpdate update,
  }) async {
    try {
      final dto = await _client.updateConnection(
        tenantId: tenantId,
        id: id,
        body: _updateBody(update),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Connection> associateCredential({
    required String tenantId,
    required String id,
    required String credentialRef,
  }) async {
    try {
      final dto = await _client.updateConnection(
        tenantId: tenantId,
        id: id,
        body: {'credentialRef': credentialRef.trim()},
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Connection> removeCredentialAssociation({
    required String tenantId,
    required String id,
  }) async {
    try {
      final dto = await _client.updateConnection(
        tenantId: tenantId,
        id: id,
        body: {'credentialRef': ''},
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Map<String, Object?> _createBody(ConnectionDraft draft) {
    return {
      'tenantId': draft.tenantId,
      'name': draft.name,
      'type': draft.type,
      'baseUrl': draft.baseUrl,
      'authType': draft.authType,
      if (draft.credentialRef != null && draft.credentialRef!.trim().isNotEmpty)
        'credentialRef': draft.credentialRef!.trim(),
      if (draft.allowedHeaders.isNotEmpty)
        'allowedHeaders': draft.allowedHeaders,
      if (draft.metadata.isNotEmpty)
        'metadata': sanitizeConnectionMetadata(draft.metadata),
      'status': draft.status,
    };
  }

  Map<String, Object?> _updateBody(ConnectionSafeUpdate update) {
    return {
      if (update.name != null) 'name': update.name,
      if (update.allowedHeaders != null)
        'allowedHeaders': update.allowedHeaders,
      if (update.metadata != null)
        'metadata': sanitizeConnectionMetadata(update.metadata!),
      if (update.status != null) 'status': update.status,
    };
  }
}
