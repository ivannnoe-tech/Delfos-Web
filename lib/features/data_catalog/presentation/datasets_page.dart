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
import '../domain/dataset.dart';
import 'widgets/catalog_error_view.dart';
import 'widgets/catalog_info_row.dart';
import 'widgets/catalog_list_section.dart';
import 'widgets/catalog_tags.dart';

class DatasetsPage extends ConsumerWidget {
  const DatasetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(dataCatalogConfigProvider);
    final datasets = ref.watch(datasetsProvider);

    return DelfosPageScaffold(
      title: 'Catalogo de datasets',
      description: 'Listagem declarativa dos datasets foundation por tenant.',
      actions: [
        DelfosButton(
          label: 'Atualizar',
          icon: Icons.refresh,
          onPressed: () => ref.invalidate(datasetsProvider),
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
          : datasets.when(
              loading: () => const SizedBox(
                height: 320,
                child: DelfosLoadingState(message: 'Carregando datasets'),
              ),
              error: (error, stackTrace) => SizedBox(
                height: 360,
                child: CatalogErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(datasetsProvider),
                ),
              ),
              data: (items) => CatalogListSection<Dataset>(
                items: items,
                emptyTitle: 'Nenhum dataset encontrado',
                emptyDescription:
                    'Crie datasets declarativos na API para este tenant.',
                itemBuilder: (context, dataset) {
                  return _DatasetCard(dataset: dataset);
                },
              ),
            ),
    );
  }
}

class _DatasetCard extends StatelessWidget {
  const _DatasetCard({required this.dataset});

  final Dataset dataset;

  @override
  Widget build(BuildContext context) {
    return DelfosCard(
      title: dataset.name,
      trailing: DelfosBadge(label: dataset.status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dataset.description != null) ...[
            Text(dataset.description!),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogInfoRow(label: 'Chave', value: dataset.datasetKey),
          CatalogInfoRow(label: 'Origem', value: dataset.sourceType),
          CatalogInfoRow(label: 'Refresh', value: dataset.refreshMode),
          CatalogInfoRow(label: 'Schema', value: dataset.schemaMode),
          CatalogInfoRow(label: 'Campos', value: '${dataset.fieldCount}'),
          CatalogInfoRow(label: 'Campo temporal', value: dataset.timeField),
          CatalogTags(tags: dataset.tags),
        ],
      ),
    );
  }
}
