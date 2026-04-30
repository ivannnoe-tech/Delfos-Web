import 'package:dio/dio.dart';

import '../error/app_error.dart';

AppError mapDioError(Object error) {
  if (error is! DioException) {
    if (error is AppError) {
      return error;
    }

    return const AppError(
      type: AppErrorType.unknown,
      message: 'Não foi possível concluir a operação.',
    );
  }

  final response = error.response;
  final parsed = parseApiError(
    response?.data,
    statusCode: response?.statusCode,
    requestIdHeader: response?.headers.value('x-request-id'),
    correlationIdHeader: response?.headers.value('x-correlation-id'),
  );

  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout =>
      parsed.copyWith(
        type: AppErrorType.timeout,
        message: 'A API demorou mais do que o esperado para responder.',
      ),
    DioExceptionType.connectionError => parsed.copyWith(
        type: AppErrorType.unavailable,
        message: 'Não foi possível conectar à API configurada.',
      ),
    _ => parsed,
  };
}

AppError parseApiError(
  Object? data, {
  int? statusCode,
  String? requestIdHeader,
  String? correlationIdHeader,
}) {
  final payload = _normalizeMap(data);
  final payloadStatusCode = _readInt(payload, 'statusCode') ?? statusCode;
  final apiMessage = _readString(payload, 'message');
  final apiError = _readString(payload, 'error');
  final details = _readDetails(payload['details']);

  return AppError(
    type: _mapStatus(payloadStatusCode),
    message: _friendlyMessage(payloadStatusCode, apiMessage),
    code: apiError,
    statusCode: payloadStatusCode,
    requestId: _readString(payload, 'requestId') ?? requestIdHeader,
    correlationId: _readString(payload, 'correlationId') ?? correlationIdHeader,
    timestamp: _readString(payload, 'timestamp'),
    path: _readString(payload, 'path'),
    method: _readString(payload, 'method'),
    details: details,
  );
}

AppErrorType _mapStatus(int? statusCode) {
  return switch (statusCode) {
    400 || 422 => AppErrorType.validation,
    401 => AppErrorType.unauthenticated,
    403 => AppErrorType.forbidden,
    404 => AppErrorType.notFound,
    502 || 503 || 504 => AppErrorType.unavailable,
    _ => AppErrorType.unknown,
  };
}

String _friendlyMessage(int? statusCode, String? apiMessage) {
  if (apiMessage != null && apiMessage.trim().isNotEmpty) {
    if (apiMessage == 'Validation failed') {
      return 'Alguns parâmetros enviados para a API são inválidos.';
    }

    if (apiMessage == 'Unexpected error.') {
      return 'A API encontrou um erro inesperado.';
    }

    return apiMessage;
  }

  return switch (statusCode) {
    400 || 422 => 'Revise os parâmetros enviados para a API.',
    401 =>
      'Configure a chave administrativa temporária para consultar este catálogo.',
    403 => 'O contexto configurado não possui permissão para esta consulta.',
    404 => 'O recurso solicitado não foi encontrado para este tenant.',
    502 || 503 || 504 => 'A API está temporariamente indisponível.',
    _ => 'A API retornou uma resposta inesperada.',
  };
}

Map<String, Object?> _normalizeMap(Object? data) {
  if (data is! Map) {
    return const {};
  }

  return {
    for (final entry in data.entries) entry.key.toString(): entry.value,
  };
}

int? _readInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

String? _readString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  return null;
}

List<String> _readDetails(Object? value) {
  if (value is List) {
    return value
        .map((detail) {
          if (detail is Map) {
            final field = detail['field'];
            final message = detail['message'];
            if (field is String && message is String) {
              return '$field: $message';
            }
            if (message is String) {
              return message;
            }
          }
          if (detail is String) {
            return detail;
          }
          return null;
        })
        .whereType<String>()
        .toList(growable: false);
  }

  if (value is Map) {
    final message = value['message'];
    if (message is String) {
      return [message];
    }
  }

  if (value is String) {
    return [value];
  }

  return const [];
}
