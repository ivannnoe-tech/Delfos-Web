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
import '../domain/query_definition.dart';
import 'widgets/catalog_error_view.dart';
import 'widgets/catalog_info_row.dart';
import 'widgets/catalog_list_section.dart';
import 'widgets/catalog_tags.dart';

class QueryDefinitionsPage extends ConsumerWidget {
  const QueryDefinitionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(dataCatalogConfigProvider);
    final definitions = ref.watch(queryDefinitionsProvider);

    return DelfosPageScaffold(
      title: 'Definicoes de consultas',
      description: 'Camada semantica declarativa, sem executar consultas.',
      actions: [
        DelfosButton(
          label: 'Atualizar',
          icon: Icons.refresh,
          onPressed: () => ref.invalidate(queryDefinitionsProvider),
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
                  message: 'Carregando definicoes de consultas',
                ),
              ),
              error: (error, stackTrace) => SizedBox(
                height: 360,
                child: CatalogErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(queryDefinitionsProvider),
                ),
              ),
              data: (items) => CatalogListSection<QueryDefinition>(
                items: items,
                emptyTitle: 'Nenhuma definicao encontrada',
                emptyDescription:
                    'Crie query definitions na API para este tenant.',
                itemBuilder: (context, definition) {
                  return _QueryDefinitionCard(definition: definition);
                },
              ),
            ),
    );
  }
}

class _QueryDefinitionCard extends StatelessWidget {
  const _QueryDefinitionCard({required this.definition});

  final QueryDefinition definition;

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
          CatalogInfoRow(label: 'Chave', value: definition.queryKey),
          CatalogInfoRow(label: 'Tipo', value: definition.type),
          CatalogInfoRow(label: 'Dataset', value: definition.datasetId),
          CatalogInfoRow(label: 'Metricas', value: '${definition.metricCount}'),
          CatalogInfoRow(
            label: 'Dimensoes',
            value: '${definition.dimensionCount}',
          ),
          CatalogInfoRow(label: 'Filtros', value: '${definition.filterCount}'),
          CatalogInfoRow(
            label: 'Limite padrao',
            value: definition.defaultLimit?.toString(),
          ),
          CatalogInfoRow(label: 'Campo temporal', value: definition.timeField),
          CatalogTags(tags: definition.tags),
        ],
      ),
    );
  }
}
