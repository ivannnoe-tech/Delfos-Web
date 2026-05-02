const executionRequestEventTypes = [
  'requested',
  'accepted',
  'status_changed',
  'blocked',
  'failed',
  'completed_demo',
  'not_supported',
  'note_added',
];

const creatableExecutionRequestEventTypes = [
  'note_added',
  'status_changed',
  'accepted',
  'blocked',
  'failed',
  'completed_demo',
  'not_supported',
];

class ExecutionRequestEvent {
  const ExecutionRequestEvent({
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

class ExecutionRequestEventDraft {
  const ExecutionRequestEventDraft({
    required this.tenantId,
    required this.eventType,
    this.nextStatus,
    this.message,
    this.reason,
    this.metadata = const {},
  });

  final String tenantId;
  final String eventType;
  final String? nextStatus;
  final String? message;
  final String? reason;
  final Map<String, Object?> metadata;
}
