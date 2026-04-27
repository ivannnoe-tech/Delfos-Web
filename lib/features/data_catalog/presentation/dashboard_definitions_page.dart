import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../shared/layout/delfos_page_scaffold.dart';
import '../../../shared/widgets/delfos_badge.dart';
import '../../../shared/widgets/delfos_button.dart';
import '../../../shared/widgets/delfos_card.dart';
import '../../../shared/widgets/delfos_states.dart';
import '../application/data_catalog_config_provider.dart';
import '../application/data_catalog_providers.dart';
import '../domain/dashboard_definition.dart';
import 'widgets/catalog_error_view.dart';
import 'widgets/catalog_info_row.dart';
import 'widgets/catalog_list_section.dart';
import 'widgets/catalog_tags.dart';

class DashboardDefinitionsPage extends ConsumerWidget {
  const DashboardDefinitionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(dataCatalogConfigProvider);
    final definitions = ref.watch(dashboardDefinitionsProvider);

    return DelfosPageScaffold(
      title: 'Definicoes de dashboards',
      description: 'Dashboards declarativos, sem renderizacao real nesta fase.',
      actions: [
        DelfosButton(
          label: 'Atualizar',
          icon: Icons.refresh,
          onPressed: () => ref.invalidate(dashboardDefinitionsProvider),
          variant: DelfosButtonVariant.secondary,
        ),
      ],
      child: !config.canReadCatalog
          ? SizedBox(
              height: 320,
              child: DelfosConfigurationState(
                description: config.missingMessage,
              ),
            )
          : definitions.when(
              loading: () => const SizedBox(
                height: 320,
                child: DelfosLoadingState(
                  message: 'Carregando definicoes de dashboards',
                ),
              ),
              error: (error, stackTrace) => SizedBox(
                height: 360,
                child: CatalogErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(dashboardDefinitionsProvider),
                ),
              ),
              data: (items) => CatalogListSection<DashboardDefinition>(
                items: items,
                emptyTitle: 'Nenhuma definicao encontrada',
                emptyDescription:
                    'Crie dashboard definitions na API para este tenant.',
                itemBuilder: (context, definition) {
                  return _DashboardDefinitionCard(definition: definition);
                },
              ),
            ),
    );
  }
}

class _DashboardDefinitionCard extends StatelessWidget {
  const _DashboardDefinitionCard({required this.definition});

  final DashboardDefinition definition;

  @override
  Widget build(BuildContext context) {
    return DelfosCard(
      title: definition.name,
      trailing: DelfosBadge(label: definition.status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (definition.description != null) ...[
            Text(definition.description!),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogInfoRow(label: 'Chave', value: definition.dashboardKey),
          CatalogInfoRow(label: 'Visibilidade', value: definition.visibility),
          CatalogInfoRow(label: 'Secoes', value: '${definition.sectionCount}'),
          CatalogInfoRow(label: 'Widgets', value: '${definition.widgetCount}'),
          CatalogInfoRow(label: 'Filtros', value: '${definition.filterCount}'),
          CatalogTags(tags: definition.tags),
        ],
      ),
    );
  }
}
