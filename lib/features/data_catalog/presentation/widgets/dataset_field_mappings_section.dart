import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../field_mappings/domain/field_mapping.dart';
import '../../application/dataset_field_mappings_provider.dart';
import '../../domain/dataset.dart';

class DatasetFieldMappingsSection extends ConsumerWidget {
  const DatasetFieldMappingsSection({
    required this.dataset,
    super.key,
  });

  final Dataset dataset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mappings = ref.watch(datasetFieldMappingsProvider(dataset));

    return mappings.when(
      loading: () => const _DatasetMappingsLoading(),
      error: (error, stackTrace) => _DatasetMappingsError(
        error: error,
        onRetry: () => ref.invalidate(datasetFieldMappingsProvider(dataset)),
      ),
      data: (items) => _DatasetMappingsContent(
        dataset: dataset,
        mappings: items,
      ),
    );
  }
}

class _DatasetMappingsContent extends StatelessWidget {
  const _DatasetMappingsContent({
    required this.dataset,
    required this.mappings,
  });

  final Dataset dataset;
  final List<FieldMapping> mappings;

  @override
  Widget build(BuildContext context) {
    final activeCount =
        mappings.where((mapping) => mapping.status == 'active').length;
    final incompleteCount = mappings.length - activeCount;
    final statusLabel = mappings.isEmpty
        ? 'Sem mapeamentos'
        : incompleteCount > 0
            ? 'Mapeamentos incompletos'
            : 'Mapeamentos declarativos';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CatalogBadge(
              label: statusLabel,
              tone: mappings.isEmpty
                  ? CatalogBadgeTone.neutral
                  : incompleteCount > 0
                      ? CatalogBadgeTone.warning
                      : CatalogBadgeTone.success,
            ),
            CatalogBadge(
              label: countLabel(mappings.length, 'mapping', 'mappings'),
              tone: CatalogBadgeTone.info,
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.sm),
        Text(
          'Relacao declarativa por datasetKey. Nenhum discovery, validacao real, '
          'query, sync ou conector e executado por este bloco.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.md),
        if (mappings.isEmpty)
          Text(
            'Sem mapeamentos para este dataset no contrato atual.',
            style: Theme.of(context).textTheme.bodySmall,
          )
        else ...[
          for (final mapping in mappings.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: DelfosSpacing.sm),
              child: _DatasetMappingSummary(mapping: mapping),
            ),
          if (mappings.length > 5)
            Text(
              '+${mappings.length - 5} mapeamentos adicionais.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
        ],
        const SizedBox(height: DelfosSpacing.md),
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
    );
  }
}

class _DatasetMappingSummary extends StatelessWidget {
  const _DatasetMappingSummary({required this.mapping});

  final FieldMapping mapping;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        color: colors.surfaceContainerLowest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${mapping.safeSourcePath} -> ${mapping.safeTargetField}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: DelfosTypography.labelWeight,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              CatalogBadge(
                label: mapping.status,
                tone: statusTone(mapping.status),
                compact: true,
              ),
              CatalogBadge(
                label: mapping.targetType,
                tone: typeTone(mapping.targetType),
                compact: true,
              ),
              if (mapping.transform != null)
                CatalogBadge(
                  label: mapping.transform!,
                  tone: CatalogBadgeTone.neutral,
                  compact: true,
                ),
              if (mapping.connectionId != null)
                CatalogBadge(
                  label: 'connection ${mapping.connectionId}',
                  tone: CatalogBadgeTone.info,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            'ID ${mapping.shortId}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
          ),
        ],
      ),
    );
  }
}

class _DatasetMappingsLoading extends StatelessWidget {
  const _DatasetMappingsLoading();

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
            'Carregando mapeamentos do dataset',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class _DatasetMappingsError extends StatelessWidget {
  const _DatasetMappingsError({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError ? error as AppError : null;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        border: Border.all(color: colors.error.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        color: colors.errorContainer.withValues(alpha: 0.28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nao foi possivel carregar os mapeamentos',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colors.onErrorContainer,
                  fontWeight: DelfosTypography.labelWeight,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            appError?.message ??
                'A API retornou uma falha ao buscar o De-Para.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onErrorContainer,
                ),
          ),
          if (appError?.requestId != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Request ID: ${appError!.requestId}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                    fontFamily: 'monospace',
                  ),
            ),
          ],
          if (appError?.correlationId != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Correlation ID: ${appError!.correlationId}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                    fontFamily: 'monospace',
                  ),
            ),
          ],
          const SizedBox(height: DelfosSpacing.sm),
          DelfosButton(
            label: 'Tentar novamente',
            icon: Icons.refresh,
            variant: DelfosButtonVariant.secondary,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
