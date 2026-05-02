const executionRequestKinds = ['query', 'dashboard', 'report'];
const executionRequestStatuses = [
  'queued',
  'accepted',
  'blocked',
  'failed',
  'completed_demo',
  'not_supported',
];
const executionRequestModes = ['demo', 'dry_run', 'future_runtime'];

class ExecutionRequest {
  const ExecutionRequest({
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

class ExecutionRequestDraft {
  const ExecutionRequestDraft({
    required this.tenantId,
    required this.kind,
    required this.mode,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
    this.reportDefinitionId,
    this.metadata = const {},
  });

  final String tenantId;
  final String kind;
  final String mode;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final String? reportDefinitionId;
  final Map<String, Object?> metadata;
}
