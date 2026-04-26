enum AppErrorType {
  validation,
  unauthenticated,
  forbidden,
  timeout,
  unavailable,
  unexpectedContract,
  unknown,
}

class AppError {
  const AppError({
    required this.type,
    required this.message,
    this.code,
    this.requestId,
  });

  final AppErrorType type;
  final String message;
  final String? code;
  final String? requestId;
}
