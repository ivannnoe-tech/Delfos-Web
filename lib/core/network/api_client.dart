import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../error/app_error.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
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
        handler.next(options);
      },
    ),
  );

  return dio;
});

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
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

AppError mapDioError(Object error) {
  if (error is! DioException) {
    return const AppError(
      type: AppErrorType.unknown,
      message: 'Não foi possível concluir a operação.',
    );
  }

  final requestId = error.response?.headers.value('x-request-id');
  final data = error.response?.data;
  final safeMessage = _extractSafeMessage(data);

  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout =>
      AppError(
        type: AppErrorType.timeout,
        message: 'A API demorou mais do que o esperado para responder.',
        requestId: requestId,
      ),
    _ => AppError(
        type: _mapStatus(error.response?.statusCode),
        message: safeMessage ?? 'A API retornou uma resposta inesperada.',
        requestId: requestId,
      ),
  };
}

AppErrorType _mapStatus(int? statusCode) {
  return switch (statusCode) {
    400 || 422 => AppErrorType.validation,
    401 => AppErrorType.unauthenticated,
    403 => AppErrorType.forbidden,
    502 || 503 || 504 => AppErrorType.unavailable,
    _ => AppErrorType.unknown,
  };
}

String? _extractSafeMessage(Object? data) {
  if (data is Map) {
    final message = data['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
  }

  return null;
}
