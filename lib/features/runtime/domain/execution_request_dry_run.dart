class ExecutionRequestReadinessItem {
  const ExecutionRequestReadinessItem({
    required this.code,
    required this.message,
    this.target,
  });

  final String code;
  final String message;
  final String? target;
}

class ExecutionRequestDryRunResult {
  const ExecutionRequestDryRunResult({
    required this.executionRequestId,
    required this.requestKey,
    required this.kind,
    required this.recommendedStatus,
    required this.checks,
    required this.warnings,
    required this.blockers,
    required this.mode,
    required this.message,
    required this.reason,
    this.ready,
  });

  final String executionRequestId;
  final String requestKey;
  final String kind;
  final String recommendedStatus;
  final bool? ready;
  final List<ExecutionRequestReadinessItem> checks;
  final List<ExecutionRequestReadinessItem> warnings;
  final List<ExecutionRequestReadinessItem> blockers;
  final String mode;
  final String message;
  final String reason;
}
