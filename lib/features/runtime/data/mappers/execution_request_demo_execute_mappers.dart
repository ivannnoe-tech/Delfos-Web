import '../../../../core/security/sensitive_values.dart';
import '../../domain/execution_request_demo_execute.dart';
import '../dto/execution_request_demo_execute_dto.dart';

extension ExecutionRequestDemoExecuteDtoMapper
    on ExecutionRequestDemoExecuteDto {
  ExecutionRequestDemoExecuteResult toDomain() {
    return ExecutionRequestDemoExecuteResult(
      executionRequestId: _safeText(executionRequestId),
      requestKey: _safeText(requestKey),
      kind: _safeText(kind),
      status: _safeText(status),
      mode: _safeText(mode),
      generatedAt: _safeText(generatedAt),
      ready: ready,
      summary: _safeText(summary),
      checksCount: checksCount,
      warningsCount: warningsCount,
      blockersCount: blockersCount,
      demoResult: demoResult?.toDomain(),
      message: _safeText(message),
      reason: _safeText(reason),
    );
  }
}

extension ExecutionRequestDemoResultDtoMapper on ExecutionRequestDemoResultDto {
  ExecutionRequestDemoResult toDomain() {
    return ExecutionRequestDemoResult(
      query: query?.toDomain(),
      dashboard: dashboard?.toDomain(),
      report: report?.toDomain(),
    );
  }
}

extension ExecutionRequestDemoQueryResultDtoMapper
    on ExecutionRequestDemoQueryResultDto {
  ExecutionRequestDemoQueryResult toDomain() {
    return ExecutionRequestDemoQueryResult(
      sampleRows: sampleRows
          .map(sanitizeDeclarativeMetadata)
          .where((row) => row.isNotEmpty)
          .toList(growable: false),
      sampleMetrics: sampleMetrics
          .map((metric) => metric.toDomain())
          .where((metric) => metric.key != '-' && metric.label != '-')
          .toList(growable: false),
    );
  }
}

extension ExecutionRequestDemoDashboardResultDtoMapper
    on ExecutionRequestDemoDashboardResultDto {
  ExecutionRequestDemoDashboardResult toDomain() {
    return ExecutionRequestDemoDashboardResult(
      sampleWidgets: sampleWidgets
          .map((widget) => widget.toDomain())
          .where((widget) => widget.widgetKey != '-' && widget.title != '-')
          .toList(growable: false),
    );
  }
}

extension ExecutionRequestDemoReportResultDtoMapper
    on ExecutionRequestDemoReportResultDto {
  ExecutionRequestDemoReportResult toDomain() {
    return ExecutionRequestDemoReportResult(
      sampleReportBlocks: sampleReportBlocks
          .map((block) => block.toDomain())
          .where((block) => block.blockKey != '-' && block.title != '-')
          .toList(growable: false),
      exportPreview: _safeOptional(exportPreview),
    );
  }
}

extension ExecutionRequestDemoMetricDtoMapper on ExecutionRequestDemoMetricDto {
  ExecutionRequestDemoMetric toDomain() {
    return ExecutionRequestDemoMetric(
      key: _safeText(key),
      label: _safeText(label),
      value: value,
      unit: _safeOptional(unit),
    );
  }
}

extension ExecutionRequestDemoWidgetDtoMapper on ExecutionRequestDemoWidgetDto {
  ExecutionRequestDemoWidget toDomain() {
    return ExecutionRequestDemoWidget(
      widgetKey: _safeText(widgetKey),
      title: _safeText(title),
      type: _safeText(type),
      status: _safeText(status),
      sampleMetrics: sampleMetrics
          .map((metric) => metric.toDomain())
          .where((metric) => metric.key != '-' && metric.label != '-')
          .toList(growable: false),
    );
  }
}

extension ExecutionRequestDemoReportBlockDtoMapper
    on ExecutionRequestDemoReportBlockDto {
  ExecutionRequestDemoReportBlock toDomain() {
    return ExecutionRequestDemoReportBlock(
      blockKey: _safeText(blockKey),
      title: _safeText(title),
      type: _safeText(type),
      status: _safeText(status),
    );
  }
}

String _safeText(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}

String? _safeOptional(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}
