import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request_demo_execute.dart';

class ExecutionRequestDemoResultContent extends StatelessWidget {
  const ExecutionRequestDemoResultContent({
    required this.result,
    super.key,
  });

  final ExecutionRequestDemoResult? result;

  @override
  Widget build(BuildContext context) {
    final value = result;
    if (value == null || value.isEmpty) {
      return Text(
        'Nenhum demoResult informado pela API.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (value.query != null) _QueryDemoResult(result: value.query!),
        if (value.dashboard != null) ...[
          const SizedBox(height: DelfosSpacing.sm),
          _DashboardDemoResult(result: value.dashboard!),
        ],
        if (value.report != null) ...[
          const SizedBox(height: DelfosSpacing.sm),
          _ReportDemoResult(result: value.report!),
        ],
      ],
    );
  }
}

class _QueryDemoResult extends StatelessWidget {
  const _QueryDemoResult({required this.result});

  final ExecutionRequestDemoQueryResult result;

  @override
  Widget build(BuildContext context) {
    return _DemoGroup(
      title: 'demoResult.query',
      children: [
        _DemoMetrics(metrics: result.sampleMetrics),
        const SizedBox(height: DelfosSpacing.xs),
        _DemoRows(rows: result.sampleRows),
      ],
    );
  }
}

class _DashboardDemoResult extends StatelessWidget {
  const _DashboardDemoResult({required this.result});

  final ExecutionRequestDemoDashboardResult result;

  @override
  Widget build(BuildContext context) {
    return _DemoGroup(
      title: 'demoResult.dashboard',
      children: [
        if (result.sampleWidgets.isEmpty)
          const Text('Nenhum widget fictício informado.')
        else
          for (final demoWidget in result.sampleWidgets)
            Padding(
              padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
              child: CatalogMetadataBlock(
                values: sanitizeDeclarativeMetadata({
                  'widgetKey': demoWidget.widgetKey,
                  'title': demoWidget.title,
                  'type': demoWidget.type,
                  'status': demoWidget.status,
                  'sampleMetrics': demoWidget.sampleMetrics
                      .map(_metricMetadata)
                      .toList(growable: false),
                }),
              ),
            ),
      ],
    );
  }
}

class _ReportDemoResult extends StatelessWidget {
  const _ReportDemoResult({required this.result});

  final ExecutionRequestDemoReportResult result;

  @override
  Widget build(BuildContext context) {
    return _DemoGroup(
      title: 'demoResult.report',
      children: [
        if (result.exportPreview != null)
          CatalogDetailRow(
            label: 'Export preview',
            value: _safeDisplay(result.exportPreview!),
          ),
        if (result.sampleReportBlocks.isEmpty)
          const Text('Nenhum bloco fictício informado.')
        else
          for (final block in result.sampleReportBlocks)
            Padding(
              padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
              child: CatalogMetadataBlock(
                values: sanitizeDeclarativeMetadata({
                  'blockKey': block.blockKey,
                  'title': block.title,
                  'type': block.type,
                  'status': block.status,
                }),
              ),
            ),
      ],
    );
  }
}

class _DemoMetrics extends StatelessWidget {
  const _DemoMetrics({required this.metrics});

  final List<ExecutionRequestDemoMetric> metrics;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) {
      return const Text('Nenhuma métrica fictícia informada.');
    }

    return CatalogMetadataBlock(
      values: {
        'sampleMetrics': metrics.map(_metricMetadata).toList(growable: false),
      },
    );
  }
}

class _DemoRows extends StatelessWidget {
  const _DemoRows({required this.rows});

  final List<Map<String, Object?>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Text('Nenhuma linha fictícia informada.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CatalogDetailLabel(label: 'sampleRows'),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
            child: CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(row),
            ),
          ),
      ],
    );
  }
}

class _DemoGroup extends StatelessWidget {
  const _DemoGroup({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CatalogDetailLabel(label: title),
        const SizedBox(height: DelfosSpacing.xs),
        ...children,
      ],
    );
  }
}

Map<String, Object?> _metricMetadata(ExecutionRequestDemoMetric metric) {
  return sanitizeDeclarativeMetadata({
    'key': metric.key,
    'label': metric.label,
    'value': metric.value,
    'unit': metric.unit,
  });
}

String _safeDisplay(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}
