class ApiHealthStatusDto {
  const ApiHealthStatusDto({this.status});

  factory ApiHealthStatusDto.fromJson(Map<String, Object?> json) {
    return ApiHealthStatusDto(status: json['status'] as String?);
  }

  final String? status;
}
