import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_badge.dart';
import 'catalog_models.dart';

class CatalogDetailRow extends StatelessWidget {
  const CatalogDetailRow({
    required this.label,
    required this.value,
    this.monospace = false,
    super.key,
  });

  final String label;
  final String? value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final displayValue = value == null || value!.trim().isEmpty ? '-' : value!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DelfosSpacing.xxs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 360;
          final labelText = Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          );
          final valueText = SelectableText(
            displayValue,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: monospace ? 'monospace' : null,
                ),
          );

          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelText,
                const SizedBox(height: DelfosSpacing.xxs),
                valueText,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 132, child: labelText),
              Expanded(child: valueText),
            ],
          );
        },
      ),
    );
  }
}

class CatalogDetailChips extends StatelessWidget {
  const CatalogDetailChips({
    required this.values,
    super.key,
  });

  final List<String> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const Text('-');
    }

    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      children: [
        for (final value in values)
          CatalogBadge(
            label: value,
            tone: CatalogBadgeTone.neutral,
            compact: true,
          ),
      ],
    );
  }
}

class CatalogDetailLabel extends StatelessWidget {
  const CatalogDetailLabel({
    required this.label,
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: DelfosTypography.labelWeight,
          ),
    );
  }
}

class CatalogDetailTable extends StatelessWidget {
  const CatalogDetailTable({
    required this.columns,
    required this.rows,
    this.emptyLabel = 'Nenhum item declarado.',
    super.key,
  });

  final List<CatalogTableColumn> columns;
  final List<List<String>> rows;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (rows.isEmpty) {
      return Text(
        emptyLabel,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(DelfosRadius.sm),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 36,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 56,
          columnSpacing: DelfosSpacing.lg,
          headingRowColor: WidgetStatePropertyAll(colors.surfaceContainerLow),
          columns: [
            for (final column in columns)
              DataColumn(
                label: Text(
                  column.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: DelfosTypography.labelWeight,
                        color: colors.onSurface,
                      ),
                ),
              ),
          ],
          rows: [
            for (final row in rows)
              DataRow(
                cells: [
                  for (var index = 0; index < columns.length; index += 1)
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: Text(
                          index < row.length ? row[index] : '-',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class CatalogMetadataBlock extends StatelessWidget {
  const CatalogMetadataBlock({
    required this.values,
    super.key,
  });

  final Map<String, Object?> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const Text('-');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in values.entries)
          CatalogDetailRow(
            label: entry.key,
            value: _formatValue(entry.value),
            monospace: true,
          ),
      ],
    );
  }
}

String formatCatalogValue(Object? value) => _formatValue(value);

String _formatValue(Object? value) {
  if (value == null) {
    return '-';
  }

  if (value is String) {
    return value.trim().isEmpty ? '-' : value;
  }

  if (value is num || value is bool) {
    return value.toString();
  }

  if (value is Iterable) {
    if (value.isEmpty) {
      return '-';
    }

    return value.map(_formatValue).join(', ');
  }

  if (value is Map) {
    if (value.isEmpty) {
      return '-';
    }

    return value.entries
        .map((entry) => '${entry.key}: ${_formatValue(entry.value)}')
        .join(', ');
  }

  return value.toString();
}
