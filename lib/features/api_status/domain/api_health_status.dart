class ApiHealthStatus {
  const ApiHealthStatus({
    required this.isHealthy,
    required this.message,
  });

  final bool isHealthy;
  final String message;
}
