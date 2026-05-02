class ExecutionRequestDemoMetricDto {
  const ExecutionRequestDemoMetricDto({
    required this.key,
    required this.label,
    this.value,
    this.unit,
  });

  factory ExecutionRequestDemoMetricDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestDemoMetricDto(
      key: _readString(json, 'key'),
      label: _readString(json, 'label'),
      value: json['value'] is num ? json['value'] as num : null,
      unit: _readOptionalString(json, 'unit'),
    );
  }

  final String key;
  final String label;
  final num? value;
  final String? unit;
}

class ExecutionRequestDemoQueryResultDto {
  const ExecutionRequestDemoQueryResultDto({
    required this.sampleRows,
    required this.sampleMetrics,
  });

  factory ExecutionRequestDemoQueryResultDto.fromJson(
    Map<String, Object?> json,
  ) {
    return ExecutionRequestDemoQueryResultDto(
      sampleRows: _readMapList(json, 'sampleRows'),
      sampleMetrics: _readMetricList(json, 'sampleMetrics'),
    );
  }

  final List<Map<String, Object?>> sampleRows;
  final List<ExecutionRequestDemoMetricDto> sampleMetrics;
}

class ExecutionRequestDemoWidgetDto {
  const ExecutionRequestDemoWidgetDto({
    required this.widgetKey,
    required this.title,
    required this.type,
    required this.status,
    required this.sampleMetrics,
  });

  factory ExecutionRequestDemoWidgetDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestDemoWidgetDto(
      widgetKey: _readString(json, 'widgetKey'),
      title: _readString(json, 'title'),
      type: _readString(json, 'type'),
      status: _readString(json, 'status'),
      sampleMetrics: _readMetricList(json, 'sampleMetrics'),
    );
  }

  final String widgetKey;
  final String title;
  final String type;
  final String status;
  final List<ExecutionRequestDemoMetricDto> sampleMetrics;
}

class ExecutionRequestDemoDashboardResultDto {
  const ExecutionRequestDemoDashboardResultDto({
    required this.sampleWidgets,
  });

  factory ExecutionRequestDemoDashboardResultDto.fromJson(
    Map<String, Object?> json,
  ) {
    return ExecutionRequestDemoDashboardResultDto(
      sampleWidgets: _readWidgetList(json, 'sampleWidgets'),
    );
  }

  final List<ExecutionRequestDemoWidgetDto> sampleWidgets;
}

class ExecutionRequestDemoReportBlockDto {
  const ExecutionRequestDemoReportBlockDto({
    required this.blockKey,
    required this.title,
    required this.type,
    required this.status,
  });

  factory ExecutionRequestDemoReportBlockDto.fromJson(
    Map<String, Object?> json,
  ) {
    return ExecutionRequestDemoReportBlockDto(
      blockKey: _readString(json, 'blockKey'),
      title: _readString(json, 'title'),
      type: _readString(json, 'type'),
      status: _readString(json, 'status'),
    );
  }

  final String blockKey;
  final String title;
  final String type;
  final String status;
}

class ExecutionRequestDemoReportResultDto {
  const ExecutionRequestDemoReportResultDto({
    required this.sampleReportBlocks,
    this.exportPreview,
  });

  factory ExecutionRequestDemoReportResultDto.fromJson(
    Map<String, Object?> json,
  ) {
    return ExecutionRequestDemoReportResultDto(
      sampleReportBlocks: _readReportBlockList(json, 'sampleReportBlocks'),
      exportPreview: _readOptionalString(json, 'exportPreview'),
    );
  }

  final List<ExecutionRequestDemoReportBlockDto> sampleReportBlocks;
  final String? exportPreview;
}

class ExecutionRequestDemoResultDto {
  const ExecutionRequestDemoResultDto({
    this.query,
    this.dashboard,
    this.report,
  });

  factory ExecutionRequestDemoResultDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestDemoResultDto(
      query: _readObject(
        json,
        'query',
        ExecutionRequestDemoQueryResultDto.fromJson,
      ),
      dashboard: _readObject(
        json,
        'dashboard',
        ExecutionRequestDemoDashboardResultDto.fromJson,
      ),
      report: _readObject(
        json,
        'report',
        ExecutionRequestDemoReportResultDto.fromJson,
      ),
    );
  }

  final ExecutionRequestDemoQueryResultDto? query;
  final ExecutionRequestDemoDashboardResultDto? dashboard;
  final ExecutionRequestDemoReportResultDto? report;
}

class ExecutionRequestDemoExecuteDto {
  const ExecutionRequestDemoExecuteDto({
    required this.executionRequestId,
    required this.requestKey,
    required this.kind,
    required this.status,
    required this.mode,
    required this.generatedAt,
    required this.summary,
    required this.message,
    required this.reason,
    this.ready,
    this.checksCount,
    this.warningsCount,
    this.blockersCount,
    this.demoResult,
  });

  factory ExecutionRequestDemoExecuteDto.fromJson(Map<String, Object?> json) {
    return ExecutionRequestDemoExecuteDto(
      executionRequestId: _readString(json, 'executionRequestId'),
      requestKey: _readString(json, 'requestKey'),
      kind: _readString(json, 'kind'),
      status: _readString(json, 'status'),
      mode: _readString(json, 'mode'),
      generatedAt: _readString(json, 'generatedAt'),
      ready: json['ready'] is bool ? json['ready'] as bool : null,
      summary: _readString(json, 'summary'),
      checksCount: _readInt(json, 'checksCount'),
      warningsCount: _readInt(json, 'warningsCount'),
      blockersCount: _readInt(json, 'blockersCount'),
      demoResult: _readObject(
        json,
        'demoResult',
        ExecutionRequestDemoResultDto.fromJson,
      ),
      message: _readString(json, 'message'),
      reason: _readString(json, 'reason'),
    );
  }

  final String executionRequestId;
  final String requestKey;
  final String kind;
  final String status;
  final String mode;
  final String generatedAt;
  final bool? ready;
  final String summary;
  final int? checksCount;
  final int? warningsCount;
  final int? blockersCount;
  final ExecutionRequestDemoResultDto? demoResult;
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

int? _readInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

T? _readObject<T>(
  Map<String, Object?> json,
  String key,
  T Function(Map<String, Object?> json) mapper,
) {
  final value = json[key];
  if (value is! Map) {
    return null;
  }
  return mapper({
    for (final entry in value.entries) entry.key.toString(): entry.value,
  });
}

List<Map<String, Object?>> _readMapList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! List) {
    return const [];
  }
  return value
      .whereType<Map>()
      .map(
        (item) => {
          for (final entry in item.entries) entry.key.toString(): entry.value,
        },
      )
      .toList(growable: false);
}

List<ExecutionRequestDemoMetricDto> _readMetricList(
  Map<String, Object?> json,
  String key,
) {
  return _readMapList(json, key)
      .map(ExecutionRequestDemoMetricDto.fromJson)
      .toList(growable: false);
}

List<ExecutionRequestDemoWidgetDto> _readWidgetList(
  Map<String, Object?> json,
  String key,
) {
  return _readMapList(json, key)
      .map(ExecutionRequestDemoWidgetDto.fromJson)
      .toList(growable: false);
}

List<ExecutionRequestDemoReportBlockDto> _readReportBlockList(
  Map<String, Object?> json,
  String key,
) {
  return _readMapList(json, key)
      .map(ExecutionRequestDemoReportBlockDto.fromJson)
      .toList(growable: false);
}
