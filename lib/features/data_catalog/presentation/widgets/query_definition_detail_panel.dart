import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/data_catalog_providers.dart';
import '../../domain/query_definition.dart';
import '../../domain/query_preview_result.dart';
import '../../domain/preview_table.dart';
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
          title: 'Query Preview Demo',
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
      loading: () => const DelfosLoadingState(
        message: 'Carregando preview demo da query',
      ),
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
      if (appError.type == AppErrorType.configurationIncomplete) {
        return DelfosConfigurationState(description: appError.message);
      }

      return DelfosErrorState(
        title: 'N\u00e3o foi poss\u00edvel gerar o preview demo.',
        description: appError.message,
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
    final rowCount = _readMetaInt(result.meta, 'rowCount') ??
        _readMetaInt(result.meta, 'rowsCount') ??
        result.rows.length;
    final source = _readFirstString(result.meta, const [
      'source',
      'generator',
      'generatedBy',
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PreviewHeader(
          mode: result.mode,
          queryKey: result.queryKey,
          generatedAt: result.generatedAt,
          rowCount: rowCount,
          source: source,
        ),
        const SizedBox(height: DelfosSpacing.md),
        if (result.rows.isEmpty)
          const DelfosEmptyState(
            title: 'Nenhuma linha gerada no preview.',
            description:
                'A API retornou o preview demo com sucesso, mas sem linhas.',
          )
        else
          _QueryPreviewTable(result: result),
        const SizedBox(height: DelfosSpacing.sm),
        _TechnicalDetails(result: result),
      ],
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader({
    required this.mode,
    required this.queryKey,
    required this.generatedAt,
    required this.rowCount,
    required this.source,
  });

  final String mode;
  final String queryKey;
  final String generatedAt;
  final int rowCount;
  final String? source;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DelfosCard(
      title: 'Query Preview Demo',
      trailing: CatalogBadge(
        label: 'mode=$mode',
        tone: CatalogBadgeTone.info,
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DelfosSpacing.sm),
            decoration: BoxDecoration(
              color: colors.tertiaryContainer.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Text(
              'Dados demonstrativos gerados pela API para preview. '
              'N\u00e3o representam dados operacionais reais.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.sm,
            children: [
              _PreviewStat(label: 'queryKey', value: queryKey),
              _PreviewStat(label: 'generatedAt', value: generatedAt),
              _PreviewStat(label: 'rowCount', value: '$rowCount'),
              if (source != null) _PreviewStat(label: 'source', value: source!),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  const _PreviewStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minWidth: 180),
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.sm,
        vertical: DelfosSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xxs),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _QueryPreviewTable extends StatelessWidget {
  const _QueryPreviewTable({required this.result});

  final QueryPreviewResult result;

  @override
  Widget build(BuildContext context) {
    final columns = _displayColumns(result);
    final rows = _displayRows(result, columns);

    if (columns.isEmpty) {
      return const DelfosEmptyState(
        title: 'Nenhuma coluna gerada no preview.',
        description:
            'A API retornou linhas, mas sem metadados suficientes para montar a tabela demo.',
      );
    }

    return DelfosCard(
      title: 'Dados demonstrativos',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: Scrollbar(
          child: SingleChildScrollView(
            child: CatalogDetailTable(
              columns: columns
                  .map((column) => CatalogTableColumn(_columnLabel(column)))
                  .toList(growable: false),
              rows: rows,
              emptyLabel: 'Nenhuma linha gerada no preview.',
            ),
          ),
        ),
      ),
    );
  }
}

class _TechnicalDetails extends StatelessWidget {
  const _TechnicalDetails({required this.result});

  final QueryPreviewResult result;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: const Text('Detalhes t\u00e9cnicos'),
        children: [
          CatalogDetailRow(
            label: 'Query ID',
            value: result.queryDefinitionId,
            monospace: true,
          ),
          CatalogDetailRow(
            label: 'Query key',
            value: result.queryKey,
            monospace: true,
          ),
          CatalogDetailRow(label: 'Mode', value: result.mode),
          CatalogDetailRow(label: 'Generated at', value: result.generatedAt),
          const SizedBox(height: DelfosSpacing.xs),
          const CatalogDetailLabel(label: 'Columns'),
          const SizedBox(height: DelfosSpacing.xxs),
          CatalogDetailTable(
            columns: const [
              CatalogTableColumn('Key'),
              CatalogTableColumn('Label'),
              CatalogTableColumn('Type'),
            ],
            rows: result.columns
                .map(
                  (column) => [
                    displayValue(column.key),
                    displayValue(column.label),
                    displayValue(column.type),
                  ],
                )
                .toList(growable: false),
            emptyLabel: 'Nenhuma coluna declarada.',
          ),
          const SizedBox(height: DelfosSpacing.xs),
          const CatalogDetailLabel(label: 'Meta'),
          const SizedBox(height: DelfosSpacing.xxs),
          CatalogMetadataBlock(values: result.meta),
        ],
      ),
    );
  }
}

List<PreviewColumn> _displayColumns(QueryPreviewResult result) {
  if (result.columns.isNotEmpty) {
    return result.columns;
  }

  if (result.rows.isEmpty) {
    return const [];
  }

  return result.rows.first.keys.map((key) {
    return PreviewColumn(key: key, label: _humanize(key), type: 'unknown');
  }).toList(growable: false);
}

List<List<String>> _displayRows(
  QueryPreviewResult result,
  List<PreviewColumn> columns,
) {
  return result.rows.map((row) {
    return columns
        .map((column) => displayValue(row[column.key]))
        .toList(growable: false);
  }).toList(growable: false);
}

String _columnLabel(PreviewColumn column) {
  final label = column.label.trim();
  if (label.isNotEmpty) {
    return label;
  }
  return _humanize(column.key);
}

String? _readFirstString(Map<String, Object?> values, List<String> keys) {
  for (final key in keys) {
    final value = values[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return null;
}

int? _readMetaInt(Map<String, Object?> meta, String key) {
  final value = meta[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

String _humanize(String value) {
  final parts = value
      .split(RegExp('[_-]+'))
      .where((part) => part.trim().isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) {
    return value;
  }

  return parts
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}
