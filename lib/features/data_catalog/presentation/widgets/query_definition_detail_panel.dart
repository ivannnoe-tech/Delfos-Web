import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/query_definition.dart';
import 'catalog_formatters.dart';

class QueryDefinitionDetailPanel extends StatelessWidget {
  const QueryDefinitionDetailPanel({required this.definition, super.key});

  final QueryDefinition definition;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: definition.name,
      subtitle: definition.queryKey,
      badges: [
        CatalogBadge(
          label: definition.status,
          tone: statusTone(definition.status),
        ),
        CatalogBadge(label: definition.type, tone: typeTone(definition.type)),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            CatalogDetailRow(label: 'Descricao', value: definition.description),
            CatalogDetailRow(
              label: 'Dataset',
              value: definition.datasetId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: definition.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Limite padrao',
              value: definition.defaultLimit?.toString(),
            ),
            CatalogDetailRow(
              label: 'Campo temporal',
              value: definition.timeField,
            ),
            const CatalogDetailLabel(label: 'Granularidades'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: definition.allowedGranularities),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: definition.tags),
            CatalogDetailRow(label: 'Criado em', value: definition.createdAt),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: definition.updatedAt,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metricas',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Field'),
                CatalogTableColumn('Aggregation'),
              ],
              rows: rowsFromMaps(
                definition.metrics,
                const ['key', 'label', 'field', 'aggregation'],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Dimensoes',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Field'),
                CatalogTableColumn('Type'),
              ],
              rows: rowsFromMaps(
                definition.dimensions,
                const ['key', 'label', 'field', 'type'],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Filtros e ordenacao',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Label'),
                CatalogTableColumn('Field'),
                CatalogTableColumn('Operator'),
                CatalogTableColumn('Required'),
              ],
              rows: rowsFromMaps(
                definition.filters,
                const ['key', 'label', 'field', 'operator', 'required'],
              ),
            ),
            const SizedBox(height: 12),
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Field'),
                CatalogTableColumn('Direction'),
              ],
              rows:
                  rowsFromMaps(definition.sorts, const ['field', 'direction']),
              emptyLabel: 'Nenhuma ordenacao declarada.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata e settings',
          children: [
            const CatalogDetailLabel(label: 'Metadata'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(values: definition.metadata),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(values: definition.settings),
          ],
        ),
      ],
    );
  }
}
