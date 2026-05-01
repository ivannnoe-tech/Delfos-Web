import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/credentials/data/clients/credentials_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetchCredentials calls tenant-scoped credentials endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = CredentialsClient(apiClient);

    await client.fetchCredentials(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/credentials');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchCredential calls tenant-scoped detail endpoint', () async {
    final apiClient = _FakeApiClient(_credentialResponse());
    final client = CredentialsClient(apiClient);

    await client.fetchCredential(tenantId: 'tenant-1', id: 'credential-1');

    expect(apiClient.path, '/api/v1/credentials/credential-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('createCredential posts protected credential payload', () async {
    final apiClient = _FakeApiClient(_credentialResponse());
    final client = CredentialsClient(apiClient);
    final body = {
      'tenantId': 'tenant-1',
      'type': 'api_key',
      'name': 'Primary',
      'secretValue': 'not-a-real-secret',
    };

    await client.createCredential(body);

    expect(apiClient.path, '/api/v1/credentials');
    expect(apiClient.body, body);
  });

  test('rotateCredential patches tenant-scoped rotate endpoint', () async {
    final apiClient = _FakeApiClient(_credentialResponse());
    final client = CredentialsClient(apiClient);

    await client.rotateCredential(
      tenantId: 'tenant-1',
      id: 'credential-1',
      body: {'secretValue': 'rotated-not-real'},
    );

    expect(apiClient.path, '/api/v1/credentials/credential-1/rotate');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, {'secretValue': 'rotated-not-real'});
  });

  test('revokeCredential patches tenant-scoped revoke endpoint', () async {
    final apiClient = _FakeApiClient(_credentialResponse());
    final client = CredentialsClient(apiClient);

    await client.revokeCredential(tenantId: 'tenant-1', id: 'credential-1');

    expect(apiClient.path, '/api/v1/credentials/credential-1/revoke');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });
}

Map<String, Object?> _credentialResponse() => {
      'id': 'credential-1',
      'credentialRef': 'cred_credential-1',
      'tenantId': 'tenant-1',
      'type': 'api_key',
      'name': 'Primary',
      'status': 'active',
      'maskedPreview': '********1234',
      'createdAt': '2026-04-26T12:00:00.000Z',
      'updatedAt': '2026-04-26T12:00:00.000Z',
    };

class _FakeApiClient implements ApiClient {
  _FakeApiClient(this.data);

  final Object? data;
  String? path;
  Map<String, Object?>? queryParameters;
  Object? body;

  @override
  Future<Response<Object?>> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;

    return Response<Object?>(
      data: data,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<Object?>> post(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;
    body = data;

    return Response<Object?>(
      data: this.data,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<Object?>> patch(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;
    body = data;

    return Response<Object?>(
      data: this.data,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<Object?>> delete(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;

    return Response<Object?>(
      data: data,
      requestOptions: RequestOptions(path: path),
    );
  }
}
