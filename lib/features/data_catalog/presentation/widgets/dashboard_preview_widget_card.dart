import 'package:flutter/material.dart';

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
      title: widget.title.trim().isEmpty ? widget.widgetKey : widget.title,
      trailing: CatalogBadge(
        label: widget.status,
        tone: widget.isDegraded
            ? CatalogBadgeTone.warning
            : CatalogBadgeTone.success,
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            CatalogMetadataBlock(values: widget.visualization),
          ],
          if (widget.isDegraded && widget.reason != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            CatalogBadge(
              label: 'degraded: ${widget.reason}',
              tone: CatalogBadgeTone.warning,
              compact: true,
            ),
          ],
          const SizedBox(height: DelfosSpacing.sm),
          _WidgetDataPreview(widget: widget),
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
      return _TablePreview(
        title: 'Dados do gráfico demo',
        data: widget.data,
        emptyLabel: 'Nenhum ponto demonstrativo retornado.',
      );
    }

    if (normalizedType == 'table' || normalizedType == 'ranking') {
      return _TablePreview(
        title: normalizedType == 'ranking' ? 'Ranking demo' : 'Tabela demo',
        data: widget.data,
        emptyLabel: 'Nenhuma linha demonstrativa retornada.',
      );
    }

    return _TablePreview(
      title: 'Dados demo',
      data: widget.data,
      emptyLabel: 'Nenhum dado demonstrativo retornado.',
    );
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CatalogDetailLabel(label: 'Valor demo'),
        const SizedBox(height: DelfosSpacing.xxs),
        SelectableText(
          formatCatalogValue(value),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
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

bool _isMetric(String type) {
  return type == 'metric_card' ||
      type == 'number' ||
      type == 'metric' ||
      type == 'kpi';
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
  List<PreviewColumn> columns,
) {
  if (columns.isEmpty) {
    return const [];
  }

  return data.rows.take(8).map((row) {
    return columns
        .map((column) => formatCatalogValue(row[column.key]))
        .toList(growable: false);
  }).toList(growable: false);
}
