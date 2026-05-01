import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

final dioProvider = Provider<Dio>((ref) {
  return createDio(foundationHeaders: AppConfig.foundationHeaders());
});

Dio createDio({
  String baseUrl = AppConfig.apiBaseUrl,
  Map<String, String> foundationHeaders = const {},
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: AppConfig.apiTimeout,
      receiveTimeout: AppConfig.apiTimeout,
      sendTimeout: AppConfig.apiTimeout,
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers.putIfAbsent('Accept', () => 'application/json');
        options.headers.addAll(foundationHeaders);
        handler.next(options);
      },
    ),
  );

  return dio;
}

class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<Response<Object?>> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) {
    return _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
    );
  }

  Future<Response<Object?>> post(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) {
    return _dio.post<Object?>(
      path,
      data: data,
      queryParameters: queryParameters,
    );
  }

  Future<Response<Object?>> patch(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) {
    return _dio.patch<Object?>(
      path,
      data: data,
      queryParameters: queryParameters,
    );
  }

  Future<Response<Object?>> delete(
    String path, {
    Map<String, Object?>? queryParameters,
  }) {
    return _dio.delete<Object?>(
      path,
      queryParameters: queryParameters,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});
