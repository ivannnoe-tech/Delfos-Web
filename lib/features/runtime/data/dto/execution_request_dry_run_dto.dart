class ExecutionRequestReadinessItemDto {
  const ExecutionRequestReadinessItemDto({
    required this.code,
    required this.message,
    this.target,
  });

  factory ExecutionRequestReadinessItemDto.fromJson(
    Map<String, Object?> json,
  ) {
    return ExecutionRequestReadinessItemDto(
      code: _readString(json, 'code'),
      message: _readString(json, 'message'),
      target: _readOptionalString(json, 'target'),
    );
  }

  final String code;
  final String message;
  final String? target;
}

class ExecutionRequestDryRunDto {
  const ExecutionRequestDryRunDto({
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

  factory ExecutionRequestDryRunDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestDryRunDto(
      executionRequestId: _readString(json, 'executionRequestId'),
      requestKey: _readString(json, 'requestKey'),
      kind: _readString(json, 'kind'),
      recommendedStatus: _readString(json, 'recommendedStatus'),
      ready: json['ready'] is bool ? json['ready'] as bool : null,
      checks: _readReadinessItems(json, 'checks'),
      warnings: _readReadinessItems(json, 'warnings'),
      blockers: _readReadinessItems(json, 'blockers'),
      mode: _readString(json, 'mode'),
      message: _readString(json, 'message'),
      reason: _readString(json, 'reason'),
    );
  }

  final String executionRequestId;
  final String requestKey;
  final String kind;
  final String recommendedStatus;
  final bool? ready;
  final List<ExecutionRequestReadinessItemDto> checks;
  final List<ExecutionRequestReadinessItemDto> warnings;
  final List<ExecutionRequestReadinessItemDto> blockers;
  final String mode;
  final String message;
  final String reason;
}

String _readString(Map<String, Object?> json, String key) {
  return (json[key] as String?)?.trim() ?? '';
}

String? _readOptionalString(Map<String, Object?> json, String key) {
  final value = _readString(json, key);
  return value.isEmpty ? null : value;
}

List<ExecutionRequestReadinessItemDto> _readReadinessItems(
  Map<String, Object?> json,
  String key,
) {
  final value = json[key];
  if (value is! List) {
    return const [];
  }
  return value
      .whereType<Map>()
      .map(
        (item) => ExecutionRequestReadinessItemDto.fromJson(
          {for (final entry in item.entries) entry.key.toString(): entry.value},
        ),
      )
      .toList(growable: false);
}
