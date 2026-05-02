class ExecutionRequestDto {
  const ExecutionRequestDto({
    required this.id,
    required this.tenantId,
    required this.requestKey,
    required this.kind,
    required this.status,
    required this.mode,
    required this.metadata,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
    this.reportDefinitionId,
    this.connectionId,
    this.datasetId,
    this.requestedByActorId,
    this.requestedByRole,
    this.reason,
    this.message,
    this.createdAt,
    this.updatedAt,
  });

  factory ExecutionRequestDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      requestKey: _readString(json, 'requestKey'),
      kind: _readString(json, 'kind'),
      status: _readString(json, 'status'),
      mode: _readString(json, 'mode'),
      queryDefinitionId: _readOptionalString(json, 'queryDefinitionId'),
      dashboardDefinitionId: _readOptionalString(json, 'dashboardDefinitionId'),
      reportDefinitionId: _readOptionalString(json, 'reportDefinitionId'),
      connectionId: _readOptionalString(json, 'connectionId'),
      datasetId: _readOptionalString(json, 'datasetId'),
      requestedByActorId: _readOptionalString(json, 'requestedByActorId'),
      requestedByRole: _readOptionalString(json, 'requestedByRole'),
      reason: _readOptionalString(json, 'reason'),
      message: _readOptionalString(json, 'message'),
      metadata: _readMap(json, 'metadata'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String requestKey;
  final String kind;
  final String status;
  final String mode;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final String? reportDefinitionId;
  final String? connectionId;
  final String? datasetId;
  final String? requestedByActorId;
  final String? requestedByRole;
  final String? reason;
  final String? message;
  final Map<String, Object?> metadata;
  final String? createdAt;
  final String? updatedAt;
}

String _readString(Map<String, Object?> json, String key) {
  return (json[key] as String?)?.trim() ?? '';
}

String? _readOptionalString(Map<String, Object?> json, String key) {
  final value = _readString(json, key);
  return value.isEmpty ? null : value;
}

Map<String, Object?> _readMap(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! Map) {
    return const {};
  }
  return {
    for (final entry in value.entries) entry.key.toString(): entry.value,
  };
}
