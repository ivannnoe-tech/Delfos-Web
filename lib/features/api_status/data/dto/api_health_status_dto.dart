class ApiHealthStatusDto {
  const ApiHealthStatusDto({
    this.status,
    this.message,
    this.service,
    this.version,
  });

  factory ApiHealthStatusDto.fromJson(Map<String, Object?> json) {
    return ApiHealthStatusDto(
      status: json['status'] as String?,
      message: json['message'] as String?,
      service: json['service'] as String?,
      version: json['version'] as String?,
    );
  }

  final String? status;
  final String? message;
  final String? service;
  final String? version;
}
