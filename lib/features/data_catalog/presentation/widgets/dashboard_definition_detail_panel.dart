import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/data_catalog_providers.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import 'catalog_formatters.dart';

class DashboardDefinitionDetailPanel extends ConsumerStatefulWidget {
  const DashboardDefinitionDetailPanel({required this.definition, super.key});

  final DashboardDefinition definition;

  @override
  ConsumerState<DashboardDefinitionDetailPanel> createState() =>
      _DashboardDefinitionDetailPanelState();
}

class _DashboardDefinitionDetailPanelState
    extends ConsumerState<DashboardDefinitionDetailPanel> {
  bool _previewRequested = false;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: widget.definition.name,
      subtitle: widget.definition.dashboardKey,
      badges: [
        CatalogBadge(
          label: widget.definition.status,
          tone: statusTone(widget.definition.status),
        ),
        CatalogBadge(
          label: widget.definition.visibility,
          tone: typeTone(widget.definition.visibility),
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
              label: 'Tenant',
              value: widget.definition.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Criado em',
              value: widget.definition.createdAt,
            ),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: widget.definition.updatedAt,
            ),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: widget.definition.tags),
          ],
        ),
        CatalogDetailSection(
          title: 'Layout',
          children: [
            CatalogMetadataBlock(values: widget.definition.layout),
          ],
        ),
        CatalogDetailSection(
          title: 'Secoes',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Title'),
                CatalogTableColumn('Order'),
                CatalogTableColumn('Layout'),
              ],
              rows: rowsFromMaps(
                widget.definition.sections,
                const ['key', 'title', 'order', 'layout'],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Widgets',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Title'),
                CatalogTableColumn('Type'),
                CatalogTableColumn('Section'),
                CatalogTableColumn('Query'),
              ],
              rows: rowsFromMaps(
                widget.definition.widgets,
                const [
                  'key',
                  'title',
                  'type',
                  'sectionKey',
                  'queryDefinitionId',
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Filtros',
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

  final DashboardDefinition definition;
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

    final preview = ref.watch(dashboardPreviewFamilyProvider(definition.id));

    return preview.when(
      loading: () => const DelfosLoadingState(),
      error: (error, _) => _PreviewErrorState(error: error),
      data: (result) => _DashboardPreviewResult(result: result),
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

class _DashboardPreviewResult extends StatelessWidget {
  const _DashboardPreviewResult({required this.result});

  final DashboardPreviewResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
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
                '${result.widgets.length} widget(s)',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (result.widgets.isEmpty)
          const DelfosEmptyState(title: 'Nenhum widget gerado no preview.')
        else
          ...result.widgets.map((widget) => _WidgetPreviewCard(widget: widget)),
      ],
    );
  }
}

class _WidgetPreviewCard extends StatelessWidget {
  const _WidgetPreviewCard({required this.widget});

  final DashboardPreviewWidget widget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (widget.isDegraded)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'degradado',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
            ],
          ),
          if (widget.reason != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 4),
              child: Text(
                widget.reason!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 6),
          if (widget.data.rows.isEmpty)
            const DelfosEmptyState(title: 'Nenhuma linha neste widget.')
          else
            CatalogDetailTable(
              columns: widget.data.columns
                  .map((c) => CatalogTableColumn(c.label))
                  .toList(growable: false),
              rows: widget.data.rows
                  .map(
                    (row) => widget.data.columns
                        .map((c) => row[c.key]?.toString() ?? '')
                        .toList(growable: false),
                  )
                  .toList(growable: false),
            ),
        ],
      ),
    );
  }
}
