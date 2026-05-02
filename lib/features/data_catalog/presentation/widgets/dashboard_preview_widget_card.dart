import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dashboard_preview_result.dart';
import '../../domain/preview_table.dart';

class DashboardPreviewWidgetCard extends StatelessWidget {
  const DashboardPreviewWidgetCard({required this.widget, super.key});

  final DashboardPreviewWidget widget;

  @override
  Widget build(BuildContext context) {
    return DelfosCard(
      title: _displayTitle(widget),
      trailing: CatalogBadge(
        label: widget.status,
        tone: _statusTone(widget.status),
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isDegraded) ...[
            _DegradedNotice(reason: widget.reason),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          _WidgetDataPreview(widget: widget),
          const SizedBox(height: DelfosSpacing.sm),
          _TechnicalDetails(widget: widget),
        ],
      ),
    );
  }
}

class _WidgetDataPreview extends StatelessWidget {
  const _WidgetDataPreview({required this.widget});

  final DashboardPreviewWidget widget;

  @override
  Widget build(BuildContext context) {
    final normalizedType = widget.type.toLowerCase().trim();

    if (_isMetric(normalizedType)) {
      return _MetricPreview(data: widget.data);
    }

    if (normalizedType == 'chart') {
      return _ChartPreview(data: widget.data);
    }

    if (normalizedType == 'table' || normalizedType == 'ranking') {
      return _TablePreview(
        title: normalizedType == 'ranking' ? 'Ranking demo' : 'Tabela demo',
        data: widget.data,
        emptyLabel: 'Nenhuma linha demonstrativa retornada.',
      );
    }

    return _UnsupportedPreview(widget: widget);
  }
}

class _MetricPreview extends StatelessWidget {
  const _MetricPreview({required this.data});

  final PreviewTableData data;

  @override
  Widget build(BuildContext context) {
    final value = _firstValue(data);
    if (value == null) {
      return const DelfosEmptyState(title: 'Nenhum valor demonstrativo.');
    }

    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _metricLabel(data),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          SelectableText(
            formatCatalogValue(value),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _ChartPreview extends StatelessWidget {
  const _ChartPreview({required this.data});

  final PreviewTableData data;

  @override
  Widget build(BuildContext context) {
    final columns = _displayColumns(data);
    final rows = _displayRows(data, columns, limit: 5);
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 156),
          padding: const EdgeInsets.all(DelfosSpacing.md),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.insert_chart_outlined,
                    color: colors.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: DelfosSpacing.xs),
                  Text(
                    'Representação demo',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.md),
              _DemoBars(values: _numericValues(data)),
              const SizedBox(height: DelfosSpacing.xs),
              Text(
                'Placeholder visual; o gráfico final não está implementado.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        const CatalogDetailLabel(label: 'Dados do gráfico demo'),
        const SizedBox(height: DelfosSpacing.xs),
        CatalogDetailTable(
          columns: columns
              .map((column) => CatalogTableColumn(column.label))
              .toList(growable: false),
          rows: rows,
          emptyLabel: 'Nenhum ponto demonstrativo retornado.',
        ),
      ],
    );
  }
}

class _DemoBars extends StatelessWidget {
  const _DemoBars({required this.values});

  final List<num> values;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final displayValues =
        values.isEmpty ? const [1, 2, 3, 2] : values.take(6).toList();
    final maxValue = displayValues
        .fold<num>(0, (max, value) => value > max ? value : max)
        .clamp(1, double.infinity);

    return SizedBox(
      height: 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final value in displayValues) ...[
            Expanded(
              child: FractionallySizedBox(
                heightFactor: (value / maxValue).clamp(0.18, 1).toDouble(),
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.52),
                    borderRadius: BorderRadius.circular(DelfosRadius.sm),
                  ),
                ),
              ),
            ),
            if (value != displayValues.last)
              const SizedBox(width: DelfosSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _TablePreview extends StatelessWidget {
  const _TablePreview({
    required this.title,
    required this.data,
    required this.emptyLabel,
  });

  final String title;
  final PreviewTableData data;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final columns = _displayColumns(data);
    final rows = _displayRows(data, columns);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CatalogDetailLabel(label: title),
        const SizedBox(height: DelfosSpacing.xs),
        CatalogDetailTable(
          columns: columns
              .map((column) => CatalogTableColumn(column.label))
              .toList(growable: false),
          rows: rows,
          emptyLabel: emptyLabel,
        ),
      ],
    );
  }
}

class _UnsupportedPreview extends StatelessWidget {
  const _UnsupportedPreview({required this.widget});

  final DashboardPreviewWidget widget;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(DelfosSpacing.sm),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Text(
            'Tipo de widget ainda não suportado no preview demo.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        _TablePreview(
          title: 'Dados demo',
          data: widget.data,
          emptyLabel: 'Nenhum dado demonstrativo retornado.',
        ),
      ],
    );
  }
}

class _DegradedNotice extends StatelessWidget {
  const _DegradedNotice({required this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final warning = colors.brightness == Brightness.dark
        ? DelfosColors.warningDark
        : DelfosColors.warning;
    final message = reason == null || reason!.trim().isEmpty
        ? 'Este widget foi retornado com status degraded.'
        : reason!.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: warning.withValues(alpha: DelfosOpacity.hover),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(
          color: warning.withValues(alpha: DelfosOpacity.selected),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_outlined, size: 18, color: colors.secondary),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: Text(
              'Status degraded: $message',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicalDetails extends StatelessWidget {
  const _TechnicalDetails({required this.widget});

  final DashboardPreviewWidget widget;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Theme.of(context).dividerColor.withValues(alpha: 0),
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: const Text('Detalhes técnicos'),
        children: [
          CatalogDetailRow(
            label: 'Widget key',
            value: widget.widgetKey,
            monospace: true,
          ),
          CatalogDetailRow(label: 'Type', value: widget.type),
          if (widget.queryDefinitionId != null)
            CatalogDetailRow(
              label: 'Query',
              value: widget.queryDefinitionId,
              monospace: true,
            ),
          if (widget.visualization.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.xs),
            const CatalogDetailLabel(label: 'Visualization'),
            const SizedBox(height: DelfosSpacing.xxs),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(widget.visualization),
            ),
          ],
        ],
      ),
    );
  }
}

CatalogBadgeTone _statusTone(String status) {
  final normalized = status.toLowerCase().trim();
  if (normalized == 'degraded') {
    return CatalogBadgeTone.warning;
  }
  if (normalized == 'ready') {
    return CatalogBadgeTone.success;
  }
  return CatalogBadgeTone.neutral;
}

String _displayTitle(DashboardPreviewWidget widget) {
  final title = widget.title.trim();
  return title.isEmpty ? widget.widgetKey : title;
}

bool _isMetric(String type) {
  return type == 'metric_card' ||
      type == 'number' ||
      type == 'metric' ||
      type == 'kpi';
}

String _metricLabel(PreviewTableData data) {
  if (data.columns.isEmpty) {
    return 'Valor demo';
  }

  final label = data.columns.first.label.trim();
  return label.isEmpty ? 'Valor demo' : label;
}

Object? _firstValue(PreviewTableData data) {
  if (data.rows.isEmpty) {
    return null;
  }

  final row = data.rows.first;
  for (final column in data.columns) {
    final value = row[column.key];
    if (value != null) {
      return value;
    }
  }

  for (final value in row.values) {
    if (value != null) {
      return value;
    }
  }

  return null;
}

List<num> _numericValues(PreviewTableData data) {
  return data.rows
      .expand((row) => row.values)
      .whereType<num>()
      .take(6)
      .toList(growable: false);
}

List<PreviewColumn> _displayColumns(PreviewTableData data) {
  if (data.columns.isNotEmpty) {
    return data.columns.take(6).toList(growable: false);
  }

  if (data.rows.isEmpty) {
    return const [];
  }

  return data.rows.first.keys.take(6).map((key) {
    return PreviewColumn(key: key, label: key, type: 'unknown');
  }).toList(growable: false);
}

List<List<String>> _displayRows(
  PreviewTableData data,
  List<PreviewColumn> columns, {
  int limit = 8,
}) {
  if (columns.isEmpty) {
    return const [];
  }

  return data.rows.take(limit).map((row) {
    return columns
        .map((column) => formatCatalogValue(row[column.key]))
        .toList(growable: false);
  }).toList(growable: false);
}
