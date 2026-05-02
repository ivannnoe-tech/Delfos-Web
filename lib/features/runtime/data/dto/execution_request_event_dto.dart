class ExecutionRequestEventDto {
  const ExecutionRequestEventDto({
    required this.id,
    required this.tenantId,
    required this.executionRequestId,
    required this.requestKey,
    required this.eventType,
    required this.metadata,
    required this.createdAt,
    this.previousStatus,
    this.nextStatus,
    this.message,
    this.reason,
    this.actorId,
    this.actorRole,
  });

  factory ExecutionRequestEventDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestEventDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      executionRequestId: _readString(json, 'executionRequestId'),
      requestKey: _readString(json, 'requestKey'),
      eventType: _readString(json, 'eventType'),
      previousStatus: _readOptionalString(json, 'previousStatus'),
      nextStatus: _readOptionalString(json, 'nextStatus'),
      message: _readOptionalString(json, 'message'),
      reason: _readOptionalString(json, 'reason'),
      actorId: _readOptionalString(json, 'actorId'),
      actorRole: _readOptionalString(json, 'actorRole'),
      metadata: _readMap(json, 'metadata'),
      createdAt: _readString(json, 'createdAt'),
    );
  }

  final String id;
  final String tenantId;
  final String executionRequestId;
  final String requestKey;
  final String eventType;
  final String? previousStatus;
  final String? nextStatus;
  final String? message;
  final String? reason;
  final String? actorId;
  final String? actorRole;
  final Map<String, Object?> metadata;
  final String createdAt;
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
