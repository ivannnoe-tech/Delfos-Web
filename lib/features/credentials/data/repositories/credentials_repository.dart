import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../domain/credential.dart';
import '../clients/credentials_client.dart';
import '../mappers/credential_mappers.dart';

final credentialsClientProvider = Provider<CredentialsClient>((ref) {
  return CredentialsClient(ref.watch(apiClientProvider));
});

final credentialsRepositoryProvider = Provider<CredentialsRepository>((ref) {
  return CredentialsRepository(ref.watch(credentialsClientProvider));
});

class CredentialsRepository {
  const CredentialsRepository(this._client);

  final CredentialsClient _client;

  Future<List<Credential>> fetchCredentials({required String tenantId}) async {
    try {
      final response = await _client.fetchCredentials(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Credential> fetchCredential({
    required String tenantId,
    required String id,
  }) async {
    try {
      final dto = await _client.fetchCredential(tenantId: tenantId, id: id);
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Credential> createCredential(CredentialDraft draft) async {
    try {
      final dto = await _client.createCredential(_createBody(draft));
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Credential> rotateCredential({
    required String tenantId,
    required String id,
    required CredentialRotation rotation,
  }) async {
    try {
      final dto = await _client.rotateCredential(
        tenantId: tenantId,
        id: id,
        body: {'secretValue': rotation.secretValue},
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Credential> revokeCredential({
    required String tenantId,
    required String id,
  }) async {
    try {
      final dto = await _client.revokeCredential(tenantId: tenantId, id: id);
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Map<String, Object?> _createBody(CredentialDraft draft) {
    return {
      'tenantId': draft.tenantId,
      if (draft.connectionId != null && draft.connectionId!.trim().isNotEmpty)
        'connectionId': draft.connectionId!.trim(),
      'type': draft.type,
      if (draft.provider != null && draft.provider!.trim().isNotEmpty)
        'provider': draft.provider!.trim(),
      'name': draft.name,
      'secretValue': draft.secretValue,
    };
  }
}
