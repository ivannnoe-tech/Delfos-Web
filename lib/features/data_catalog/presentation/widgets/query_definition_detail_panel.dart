import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/query_definition.dart';
import 'query_definition_preview_section.dart';
import 'query_definition_readiness_sections.dart';

class QueryDefinitionDetailPanel extends ConsumerStatefulWidget {
  const QueryDefinitionDetailPanel({required this.definition, super.key});

  final QueryDefinition definition;

  @override
  ConsumerState<QueryDefinitionDetailPanel> createState() =>
      _QueryDefinitionDetailPanelState();
}

class _QueryDefinitionDetailPanelState
    extends ConsumerState<QueryDefinitionDetailPanel> {
  bool _previewRequested = false;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: widget.definition.name,
      subtitle: widget.definition.queryKey,
      badges: [
        CatalogBadge(
          label: widget.definition.status,
          tone: statusTone(widget.definition.status),
        ),
        CatalogBadge(
          label: widget.definition.type,
          tone: typeTone(widget.definition.type),
        ),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            CatalogDetailRow(
              label: 'Descricao',
              value: widget.definition.description,
            ),
            CatalogDetailRow(
              label: 'Dataset',
              value: widget.definition.datasetId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: widget.definition.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Limite padrao',
              value: widget.definition.defaultLimit?.toString(),
            ),
            CatalogDetailRow(
              label: 'Campo temporal',
              value: widget.definition.timeField,
            ),
            const CatalogDetailLabel(label: 'Granularidades'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: widget.definition.allowedGranularities),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: safeCatalogTags(widget.definition.tags)),
            CatalogDetailRow(
              label: 'Criado em',
              value: widget.definition.createdAt,
            ),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: widget.definition.updatedAt,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Dataset',
          children: [
            QueryDefinitionDatasetBlock(definition: widget.definition),
          ],
        ),
        CatalogDetailSection(
          title: 'Prontidao declarativa',
          children: [
            QueryDefinitionReadinessBlock(definition: widget.definition),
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
              rows: _safeRowsFromMaps(
                widget.definition.metrics,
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
              rows: _safeRowsFromMaps(
                widget.definition.dimensions,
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
              rows: _safeRowsFromMaps(
                widget.definition.filters,
                const ['key', 'label', 'field', 'operator', 'required'],
              ),
            ),
            const SizedBox(height: 12),
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Field'),
                CatalogTableColumn('Direction'),
              ],
              rows: _safeRowsFromMaps(
                widget.definition.sorts,
                const ['field', 'direction'],
              ),
              emptyLabel: 'Nenhuma ordenacao declarada.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata e settings',
          children: [
            const CatalogDetailLabel(label: 'Metadata'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(widget.definition.metadata),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(widget.definition.settings),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Query Preview Demo',
          children: [
            QueryDefinitionPreviewSection(
              definition: widget.definition,
              previewRequested: _previewRequested,
              onRequest: () => setState(() => _previewRequested = true),
            ),
          ],
        ),
      ],
    );
  }
}

List<List<String>> _safeRowsFromMaps(
  List<Map<String, Object?>> items,
  List<String> keys,
) {
  return [
    for (final item in items)
      [
        for (final key in keys)
          displayValue(sanitizeDeclarativeValue(item[key])),
      ],
  ];
}
