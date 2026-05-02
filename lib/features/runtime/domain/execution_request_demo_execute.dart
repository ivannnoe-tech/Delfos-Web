class ExecutionRequestDemoMetric {
  const ExecutionRequestDemoMetric({
    required this.key,
    required this.label,
    required this.value,
    this.unit,
  });

  final String key;
  final String label;
  final num? value;
  final String? unit;
}

class ExecutionRequestDemoQueryResult {
  const ExecutionRequestDemoQueryResult({
    required this.sampleRows,
    required this.sampleMetrics,
  });

  final List<Map<String, Object?>> sampleRows;
  final List<ExecutionRequestDemoMetric> sampleMetrics;
}

class ExecutionRequestDemoWidget {
  const ExecutionRequestDemoWidget({
    required this.widgetKey,
    required this.title,
    required this.type,
    required this.status,
    required this.sampleMetrics,
  });

  final String widgetKey;
  final String title;
  final String type;
  final String status;
  final List<ExecutionRequestDemoMetric> sampleMetrics;
}

class ExecutionRequestDemoDashboardResult {
  const ExecutionRequestDemoDashboardResult({
    required this.sampleWidgets,
  });

  final List<ExecutionRequestDemoWidget> sampleWidgets;
}

class ExecutionRequestDemoReportBlock {
  const ExecutionRequestDemoReportBlock({
    required this.blockKey,
    required this.title,
    required this.type,
    required this.status,
  });

  final String blockKey;
  final String title;
  final String type;
  final String status;
}

class ExecutionRequestDemoReportResult {
  const ExecutionRequestDemoReportResult({
    required this.sampleReportBlocks,
    this.exportPreview,
  });

  final List<ExecutionRequestDemoReportBlock> sampleReportBlocks;
  final String? exportPreview;
}

class ExecutionRequestDemoResult {
  const ExecutionRequestDemoResult({
    this.query,
    this.dashboard,
    this.report,
  });

  final ExecutionRequestDemoQueryResult? query;
  final ExecutionRequestDemoDashboardResult? dashboard;
  final ExecutionRequestDemoReportResult? report;

  bool get isEmpty => query == null && dashboard == null && report == null;
}

class ExecutionRequestDemoExecuteResult {
  const ExecutionRequestDemoExecuteResult({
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
  final ExecutionRequestDemoResult? demoResult;
  final String message;
  final String reason;
}
