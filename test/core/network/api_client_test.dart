import 'dart:async';
import 'dart:typed_data';

import 'package:delfos_web/core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds configured temporary foundation headers to requests', () async {
    final adapter = _CapturingAdapter();
    final dio = createDio(
      baseUrl: 'http://localhost:3000',
      foundationHeaders: const {
        'x-delfos-admin-key': 'dev-only-admin-key',
        'x-delfos-tenant-id': 'tenant-1',
        'x-delfos-actor-id': 'actor-1',
        'x-delfos-actor-role': 'owner',
      },
    )..httpClientAdapter = adapter;

    await ApiClient(dio).get('/api/v1/datasets');

    expect(
      adapter.requestOptions?.headers['x-delfos-admin-key'],
      'dev-only-admin-key',
    );
    expect(adapter.requestOptions?.headers['x-delfos-tenant-id'], 'tenant-1');
    expect(adapter.requestOptions?.headers['x-delfos-actor-id'], 'actor-1');
    expect(adapter.requestOptions?.headers['x-delfos-actor-role'], 'owner');
  });
}

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? requestOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestOptions = options;

    return ResponseBody.fromString(
      '{"items":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
