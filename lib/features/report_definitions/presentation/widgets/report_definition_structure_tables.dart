import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/report_definition.dart';

/// Declarative sections table for the report definition detail panel.
class ReportSectionsTable extends StatelessWidget {
  const ReportSectionsTable({required this.definition, super.key});

  final ReportDefinition definition;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailTable(
      columns: const [
        CatalogTableColumn('Key'),
        CatalogTableColumn('Title'),
        CatalogTableColumn('Order'),
        CatalogTableColumn('Layout'),
      ],
      rows: reportSafeRowsFromMaps(
        definition.sections,
        const [
          ['key', 'sectionKey', 'id'],
          ['title'],
          ['order'],
          ['layout'],
        ],
      ),
    );
  }
}

/// Declarative blocks/widgets table for the report definition detail panel.
class ReportBlocksTable extends StatelessWidget {
  const ReportBlocksTable({required this.definition, super.key});

  final ReportDefinition definition;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailTable(
      columns: const [
        CatalogTableColumn('Key'),
        CatalogTableColumn('Title'),
        CatalogTableColumn('Type'),
        CatalogTableColumn('Section'),
        CatalogTableColumn('Query'),
      ],
      rows: reportSafeRowsFromMaps(
        definition.blocks,
        const [
          ['key', 'blockKey', 'widgetKey', 'id'],
          ['title'],
          ['type'],
          ['sectionKey'],
          ['queryDefinitionId'],
        ],
      ),
    );
  }
}

/// Declarative filters + parameters tables for the detail panel.
class ReportFiltersParametersTables extends StatelessWidget {
  const ReportFiltersParametersTables({required this.definition, super.key});

  final ReportDefinition definition;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CatalogDetailTable(
          columns: const [
            CatalogTableColumn('Key'),
            CatalogTableColumn('Label'),
            CatalogTableColumn('Field'),
            CatalogTableColumn('Operator'),
            CatalogTableColumn('Required'),
          ],
          rows: reportSafeRowsFromMaps(
            definition.filters,
            const [
              ['key', 'filterKey', 'id'],
              ['label'],
              ['field'],
              ['operator'],
              ['required'],
            ],
          ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        CatalogDetailTable(
          columns: const [
            CatalogTableColumn('Key'),
            CatalogTableColumn('Label'),
            CatalogTableColumn('Type'),
            CatalogTableColumn('Required'),
          ],
          rows: reportSafeRowsFromMaps(
            definition.parameters,
            const [
              ['key', 'parameterKey', 'id'],
              ['label'],
              ['type'],
              ['required'],
            ],
          ),
          emptyLabel: 'Nenhum parâmetro declarado.',
        ),
      ],
    );
  }
}

/// Builds sanitized table rows by reading the first available key per column.
List<List<String>> reportSafeRowsFromMaps(
  List<Map<String, Object?>> items,
  List<List<String>> keyGroups,
) {
  return [
    for (final item in items)
      [
        for (final keys in keyGroups)
          displayValue(_readFirstSafeValue(item, keys)),
      ],
  ];
}

Object? _readFirstSafeValue(Map<String, Object?> item, List<String> keys) {
  final sanitized = sanitizeDeclarativeMetadata(item);
  for (final key in keys) {
    final value = sanitized[key];
    if (value != null) {
      return value;
    }
  }
  return null;
}
