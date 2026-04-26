class ApiHealthStatus {
  const ApiHealthStatus({
    required this.isHealthy,
    required this.message,
    this.service,
    this.version,
  });

  final bool isHealthy;
  final String message;
  final String? service;
  final String? version;
}
