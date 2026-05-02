import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../domain/report_definition.dart';

class ReportDefinitionDetailPanel extends StatelessWidget {
  const ReportDefinitionDetailPanel({
    required this.definition,
    required this.queries,
    required this.dashboards,
    this.canMutate = false,
    this.mutationMessage,
    this.onEdit,
    this.onArchive,
    super.key,
  });

  final ReportDefinition definition;
  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final bool canMutate;
  final String? mutationMessage;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  @override
  Widget build(BuildContext context) {
    final query = _findQuery(definition.queryDefinitionId);
    final dashboard = _findDashboard(definition.dashboardDefinitionId);

    return CatalogDetailPanel(
      title: definition.name,
      subtitle: definition.reportKey,
      badges: [
        CatalogBadge(
          label: definition.status,
          tone: statusTone(definition.status),
        ),
        CatalogBadge(
          label: definition.visibility,
          tone: typeTone(definition.visibility),
        ),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            const _FoundationNotice(),
            const SizedBox(height: DelfosSpacing.sm),
            CatalogDetailRow(
              label: 'Descricao',
              value: definition.description,
            ),
            CatalogDetailRow(
              label: 'Tenant',
              value: definition.tenantId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Query definition',
              value: query == null
                  ? definition.queryDefinitionId
                  : '${query.name} (${query.queryKey})',
              monospace: query == null,
            ),
            CatalogDetailRow(
              label: 'Dataset resolvivel',
              value: query?.datasetId,
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Dashboard definition',
              value: dashboard == null
                  ? definition.dashboardDefinitionId
                  : '${dashboard.name} (${dashboard.dashboardKey})',
              monospace: dashboard == null,
            ),
            CatalogDetailRow(
              label: 'Criado em',
              value: definition.createdAt,
            ),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: definition.updatedAt,
            ),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: safeCatalogTags(definition.tags)),
          ],
        ),
        CatalogDetailSection(
          title: 'Acoes declarativas',
          children: [
            Text(
              mutationMessage ??
                  'Relatorio declarativo. Exportacao real sera fase futura.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (canMutate) ...[
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.sm,
                runSpacing: DelfosSpacing.xs,
                children: [
                  DelfosButton(
                    label: 'Editar relatorio',
                    icon: Icons.edit_outlined,
                    onPressed: onEdit,
                    variant: DelfosButtonVariant.secondary,
                  ),
                  DelfosButton(
                    label: 'Arquivar relatorio',
                    icon: Icons.archive_outlined,
                    onPressed: onArchive,
                    variant: DelfosButtonVariant.destructive,
                  ),
                ],
              ),
            ],
          ],
        ),
        CatalogDetailSection(
          title: 'Origem declarativa',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata({
                'queryDefinitionId': definition.queryDefinitionId,
                'query': query == null ? 'Nao resolvida' : query.name,
                'datasetId': query?.datasetId ?? 'Nao resolvido',
                'dashboardDefinitionId': definition.dashboardDefinitionId,
                'dashboard':
                    dashboard == null ? 'Nao resolvido' : dashboard.name,
                'dashboardWidgets': dashboard?.widgetCount ?? 0,
                'runtime': 'Query real/runtime real serao fases futuras',
              }),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Layout',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.layout),
            ),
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
              rows: _safeRowsFromMaps(
                definition.sections,
                const [
                  ['key', 'sectionKey', 'id'],
                  ['title'],
                  ['order'],
                  ['layout'],
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Blocos/widgets',
          children: [
            CatalogDetailTable(
              columns: const [
                CatalogTableColumn('Key'),
                CatalogTableColumn('Title'),
                CatalogTableColumn('Type'),
                CatalogTableColumn('Section'),
                CatalogTableColumn('Query'),
              ],
              rows: _safeRowsFromMaps(
                definition.blocks,
                const [
                  ['key', 'blockKey', 'widgetKey', 'id'],
                  ['title'],
                  ['type'],
                  ['sectionKey'],
                  ['queryDefinitionId'],
                ],
              ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Filtros e parametros',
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
              rows: _safeRowsFromMaps(
                definition.parameters,
                const [
                  ['key', 'parameterKey', 'id'],
                  ['label'],
                  ['type'],
                  ['required'],
                ],
              ),
              emptyLabel: 'Nenhum parametro declarado.',
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Exportacao declarativa',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.exportOptions),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'PDF/Excel/CSV ainda nao sao gerados.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata e settings',
          children: [
            const CatalogDetailLabel(label: 'Metadata'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.metadata),
            ),
            const SizedBox(height: 8),
            const CatalogDetailLabel(label: 'Settings'),
            const SizedBox(height: 4),
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(definition.settings),
            ),
          ],
        ),
      ],
    );
  }

  QueryDefinition? _findQuery(String? id) {
    final normalized = id?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    for (final query in queries) {
      if (query.id == normalized) {
        return query;
      }
    }
    return null;
  }

  DashboardDefinition? _findDashboard(String? id) {
    final normalized = id?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    for (final dashboard in dashboards) {
      if (dashboard.id == normalized) {
        return dashboard;
      }
    }
    return null;
  }
}

class _FoundationNotice extends StatelessWidget {
  const _FoundationNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Text(
          'Relatorio declarativo. Exportacao real sera fase futura. PDF/Excel/CSV ainda nao sao gerados. Query real/runtime real serao fases futuras.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

List<List<String>> _safeRowsFromMaps(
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
