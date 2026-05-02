import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/query_definition_readiness_provider.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';

class QueryDefinitionDatasetBlock extends ConsumerWidget {
  const QueryDefinitionDatasetBlock({
    required this.definition,
    super.key,
  });

  final QueryDefinition definition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readiness =
        ref.watch(queryDefinitionReadinessProvider(definition.datasetId));

    return readiness.when(
      loading: () => const _InlineLoading(
        message: 'Carregando dataset relacionado',
      ),
      error: (error, _) => _InlineError(
        error: error,
        title: 'Nao foi possivel carregar o dataset relacionado',
        onRetry: () => ref.invalidate(
          queryDefinitionReadinessProvider(definition.datasetId),
        ),
      ),
      data: (state) => _DatasetContent(state: state),
    );
  }
}

class QueryDefinitionReadinessBlock extends ConsumerWidget {
  const QueryDefinitionReadinessBlock({
    required this.definition,
    super.key,
  });

  final QueryDefinition definition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readiness =
        ref.watch(queryDefinitionReadinessProvider(definition.datasetId));

    return readiness.when(
      loading: () => const _InlineLoading(
        message: 'Verificando prontidao declarativa',
      ),
      error: (error, _) => _InlineError(
        error: error,
        title: 'Nao foi possivel verificar a prontidao declarativa',
        onRetry: () => ref.invalidate(
          queryDefinitionReadinessProvider(definition.datasetId),
        ),
      ),
      data: (state) => _ReadinessContent(state: state),
    );
  }
}

class _DatasetContent extends StatelessWidget {
  const _DatasetContent({required this.state});

  final QueryDefinitionReadiness state;

  @override
  Widget build(BuildContext context) {
    final dataset = state.dataset;

    if (!state.hasDatasetReference) {
      return const _NeutralNotice(
        title: 'Sem dataset relacionado',
        description:
            'O contrato da query definition nao trouxe datasetId. A UI nao '
            'infere relacao por nome, tag ou metadata.',
      );
    }

    if (dataset == null) {
      return const _NeutralNotice(
        title: 'Dataset nao resolvido',
        description:
            'A query possui datasetId, mas o dataset nao foi carregado pelo '
            'contrato atual.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            CatalogBadge(
              label: dataset.status,
              tone: statusTone(dataset.status),
            ),
            CatalogBadge(
              label: dataset.sourceType,
              tone: typeTone(dataset.sourceType),
            ),
            CatalogBadge(
              label: dataset.schemaMode,
              tone: typeTone(dataset.schemaMode),
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.sm),
        CatalogDetailRow(label: 'Nome', value: dataset.name),
        CatalogDetailRow(
          label: 'Dataset key',
          value: dataset.datasetKey,
          monospace: true,
        ),
        CatalogDetailRow(
          label: 'Dataset ID',
          value: dataset.id,
          monospace: true,
        ),
        CatalogDetailRow(
          label: 'Connection ID',
          value: dataset.connectionId,
          monospace: true,
        ),
        CatalogDetailRow(label: 'Refresh', value: dataset.refreshMode),
        CatalogDetailRow(label: 'Criado em', value: dataset.createdAt),
        CatalogDetailRow(label: 'Atualizado em', value: dataset.updatedAt),
        const SizedBox(height: DelfosSpacing.md),
        _FoundationNotice(dataset: dataset),
        const SizedBox(height: DelfosSpacing.md),
        Wrap(
          spacing: DelfosSpacing.sm,
          runSpacing: DelfosSpacing.sm,
          children: [
            DelfosButton(
              label: 'Abrir Datasets',
              icon: Icons.dataset_outlined,
              variant: DelfosButtonVariant.secondary,
              onPressed: () => context.go(AppRoutes.datasets.path),
            ),
            DelfosButton(
              label: 'Abrir De-Para',
              icon: Icons.open_in_new,
              variant: DelfosButtonVariant.secondary,
              onPressed: () {
                context.go(
                  Uri(
                    path: AppRoutes.fieldMappings.path,
                    queryParameters: {'datasetKey': dataset.datasetKey},
                  ).toString(),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _ReadinessContent extends StatelessWidget {
  const _ReadinessContent({required this.state});

  final QueryDefinitionReadiness state;

  @override
  Widget build(BuildContext context) {
    final dataset = state.dataset;
    final mappingTone = !state.hasMappings
        ? CatalogBadgeTone.neutral
        : state.hasIncompleteMappings
            ? CatalogBadgeTone.warning
            : CatalogBadgeTone.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            const CatalogBadge(
              label: 'Query declarativa',
              tone: CatalogBadgeTone.info,
            ),
            const CatalogBadge(
              label: 'Preview demonstrativo',
              tone: CatalogBadgeTone.warning,
            ),
            CatalogBadge(
              label: state.hasResolvedDataset
                  ? 'Dataset informado'
                  : 'Dataset pendente',
              tone: state.hasResolvedDataset
                  ? CatalogBadgeTone.success
                  : CatalogBadgeTone.neutral,
            ),
            CatalogBadge(
              label: countLabel(state.mappings.length, 'mapping', 'mappings'),
              tone: mappingTone,
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        _ReadinessItem(
          label: 'Dataset informado',
          value: dataset == null
              ? 'Nao confirmado pelo contrato carregado.'
              : '${dataset.name} (${dataset.datasetKey})',
          tone: dataset == null
              ? CatalogBadgeTone.neutral
              : CatalogBadgeTone.success,
        ),
        _ReadinessItem(
          label: 'Mapeamentos encontrados',
          value: state.hasMappings
              ? '${state.activeMappingCount} active de ${state.mappings.length}'
              : 'Nenhum De-Para retornado para o datasetKey.',
          tone: mappingTone,
        ),
        _ReadinessItem(
          label: 'Mapeamentos incompletos',
          value: state.hasMappings
              ? '${state.incompleteMappingCount} com status diferente de active'
              : 'Nao inferivel sem mapeamentos declarados.',
          tone: state.hasIncompleteMappings
              ? CatalogBadgeTone.warning
              : CatalogBadgeTone.neutral,
        ),
        const _ReadinessItem(
          label: 'Preview demo disponivel',
          value:
              'Disponivel como demonstracao. Nao executa query real nem acessa dados de cliente.',
          tone: CatalogBadgeTone.info,
        ),
        const _ReadinessItem(
          label: 'Execucao real',
          value:
              'Fase futura. Esta foundation nao executa SQL, API, sync, ingestao ou conector.',
          tone: CatalogBadgeTone.neutral,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        const _NeutralNotice(
          title: 'Validacao contra fonte real indisponivel',
          description:
              'Dataset e mapeamentos ainda nao foram validados contra fonte '
              'real. Este status indica apenas prontidao foundation/declarativa.',
        ),
      ],
    );
  }
}

class _ReadinessItem extends StatelessWidget {
  const _ReadinessItem({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final CatalogBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DelfosSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: CatalogBadge(label: label, tone: tone, compact: true),
          ),
          const SizedBox(width: DelfosSpacing.sm),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundationNotice extends StatelessWidget {
  const _FoundationNotice({required this.dataset});

  final Dataset dataset;

  @override
  Widget build(BuildContext context) {
    return _NeutralNotice(
      title: 'Dataset declarativo',
      description:
          'O dataset ${dataset.datasetKey} e configuracao foundation. Este '
          'detalhe nao faz discovery, nao testa conexao e nao valida schema '
          'contra fonte real.',
    );
  }
}

class _NeutralNotice extends StatelessWidget {
  const _NeutralNotice({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: DelfosTypography.labelWeight,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _InlineLoading extends StatelessWidget {
  const _InlineLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.error,
    required this.title,
    required this.onRetry,
  });

  final Object error;
  final String title;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError ? error as AppError : null;

    if (appError?.type == AppErrorType.configurationIncomplete) {
      return DelfosConfigurationState(description: appError!.message);
    }

    return DelfosErrorState(
      title: title,
      description: appError?.message ??
          'A API retornou uma falha ao carregar dados declarativos.',
      requestId: appError?.requestId,
      correlationId: appError?.correlationId,
      onRetry: onRetry,
    );
  }
}
