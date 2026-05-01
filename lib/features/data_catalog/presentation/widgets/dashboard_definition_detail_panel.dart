import 'package:flutter/material.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/dashboard_definition.dart';
import 'catalog_formatters.dart';
import 'dashboard_preview_demo_panel.dart';

class DashboardDefinitionDetailPanel extends StatelessWidget {
  const DashboardDefinitionDetailPanel({required this.definition, super.key});

  final DashboardDefinition definition;

  @override
  Widget build(BuildContext context) {
    return CatalogDetailPanel(
      title: definition.name,
      subtitle: definition.dashboardKey,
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
          title: 'Preview Demo',
          children: [
            DashboardPreviewDemoPanel(
              definition: definition,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Resumo',
          children: [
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
              label: 'Criado em',
              value: definition.createdAt,
            ),
            CatalogDetailRow(
              label: 'Atualizado em',
              value: definition.updatedAt,
            ),
            const CatalogDetailLabel(label: 'Tags'),
            const SizedBox(height: 4),
            CatalogDetailChips(values: definition.tags),
          ],
        ),
        CatalogDetailSection(
          title: 'Layout',
          children: [
            CatalogMetadataBlock(values: definition.layout),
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
                definition.sections,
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
                definition.widgets,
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
                definition.filters,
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
