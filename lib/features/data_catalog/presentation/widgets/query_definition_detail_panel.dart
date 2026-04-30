import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/data_catalog_providers.dart';
import '../../domain/query_definition.dart';
import '../../domain/query_preview_result.dart';
import 'catalog_formatters.dart';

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
            CatalogDetailChips(values: widget.definition.tags),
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
              rows: rowsFromMaps(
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
              rows: rowsFromMaps(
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
              rows: rowsFromMaps(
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
            CatalogMetadataBlock(values: widget.definition.metadata),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(values: widget.definition.settings),
          ],
        ),
        CatalogDetailSection(
          title: 'Preview Demo',
          children: [
            _PreviewSection(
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

class _PreviewSection extends ConsumerWidget {
  const _PreviewSection({
    required this.definition,
    required this.previewRequested,
    required this.onRequest,
  });

  final QueryDefinition definition;
  final bool previewRequested;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!previewRequested) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: DelfosButton(
          label: 'Executar Preview Demo',
          icon: Icons.play_arrow_outlined,
          onPressed: onRequest,
          variant: DelfosButtonVariant.secondary,
        ),
      );
    }

    final preview = ref.watch(queryPreviewFamilyProvider(definition.id));

    return preview.when(
      loading: () => const DelfosLoadingState(),
      error: (error, _) => _PreviewErrorState(error: error),
      data: (result) => _PreviewResult(result: result),
    );
  }
}

class _PreviewErrorState extends StatelessWidget {
  const _PreviewErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    if (error is AppError) {
      final appError = error as AppError;
      return DelfosErrorState(
        title: appError.message,
        requestId: appError.requestId,
        correlationId: appError.correlationId,
      );
    }

    return const DelfosErrorState(
      title: 'Não foi possível gerar o preview demo.',
      description: 'Tente novamente em instantes.',
    );
  }
}

class _PreviewResult extends StatelessWidget {
  const _PreviewResult({required this.result});

  final QueryPreviewResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'modo: ${result.mode}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${result.rows.length} linha(s)',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (result.rows.isEmpty)
          const DelfosEmptyState(title: 'Nenhuma linha gerada no preview.')
        else
          CatalogDetailTable(
            columns: result.columns
                .map((c) => CatalogTableColumn(c.label))
                .toList(growable: false),
            rows: result.rows
                .map(
                  (row) => result.columns
                      .map((c) => row[c.key]?.toString() ?? '')
                      .toList(growable: false),
                )
                .toList(growable: false),
          ),
      ],
    );
  }
}
