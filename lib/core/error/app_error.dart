enum AppErrorType {
  validation,
  unauthenticated,
  forbidden,
  notFound,
  timeout,
  unavailable,
  configurationIncomplete,
  unexpectedContract,
  unknown,
}

class AppError {
  const AppError({
    required this.type,
    required this.message,
    this.code,
    this.statusCode,
    this.requestId,
    this.correlationId,
    this.timestamp,
    this.path,
    this.method,
    this.details = const [],
  });

  final AppErrorType type;
  final String message;
  final String? code;
  final int? statusCode;
  final String? requestId;
  final String? correlationId;
  final String? timestamp;
  final String? path;
  final String? method;
  final List<String> details;

  AppError copyWith({
    AppErrorType? type,
    String? message,
    String? code,
    int? statusCode,
    String? requestId,
    String? correlationId,
    String? timestamp,
    String? path,
    String? method,
    List<String>? details,
  }) {
    return AppError(
      type: type ?? this.type,
      message: message ?? this.message,
      code: code ?? this.code,
      statusCode: statusCode ?? this.statusCode,
      requestId: requestId ?? this.requestId,
      correlationId: correlationId ?? this.correlationId,
      timestamp: timestamp ?? this.timestamp,
      path: path ?? this.path,
      method: method ?? this.method,
      details: details ?? this.details,
    );
  }
}
