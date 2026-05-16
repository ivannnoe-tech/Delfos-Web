// Leaf presentational widgets for the dashboard readiness block. Split out of
// `dashboard_definition_readiness_sections.dart` (via `part`) so that file
// keeps only the orchestrating widgets and stays within the size guideline.
part of 'dashboard_definition_readiness_sections.dart';

class _WidgetReadinessCard extends StatelessWidget {
  const _WidgetReadinessCard({required this.state});

  final DashboardWidgetReadiness state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final declaration = state.declaration;
    final query = state.query;
    final readiness = state.queryReadiness;
    final dataset = readiness?.dataset;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              CatalogBadge(
                label: _labelOrFallback(declaration.type, 'widget'),
                tone: typeTone(declaration.type),
              ),
              CatalogBadge(
                label: state.hasQueryReference
                    ? 'Query informada'
                    : 'Sem queryDefinitionId',
                tone: state.hasQueryReference
                    ? CatalogBadgeTone.success
                    : CatalogBadgeTone.neutral,
              ),
              if (state.hasResolvedQuery)
                CatalogBadge(
                  label: query!.status,
                  tone: statusTone(query.status),
                ),
              if (state.incompleteMappingCount > 0)
                CatalogBadge(
                  label: '${state.incompleteMappingCount} incompletos',
                  tone: CatalogBadgeTone.warning,
                ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Text(
            _labelOrFallback(declaration.title, 'Widget declarativo'),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: DelfosTypography.labelWeight,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          CatalogDetailRow(
            label: 'Widget key',
            value: sanitizeDeclarativeText(declaration.widgetKey),
            monospace: true,
          ),
          CatalogDetailRow(
            label: 'Secao',
            value: sanitizeDeclarativeText(declaration.sectionKey),
            monospace: true,
          ),
          CatalogDetailRow(
            label: 'Query ID',
            value: declaration.queryDefinitionId == null
                ? null
                : sanitizeDeclarativeText(declaration.queryDefinitionId!),
            monospace: true,
          ),
          if (!state.hasQueryReference)
            const _NeutralNotice(
              title: 'Widget sem query relacionada',
              description:
                  'O contrato do widget nao trouxe queryDefinitionId. A UI nao infere relacao por nome, tipo ou metadata.',
            )
          else if (!state.hasResolvedQuery)
            const _NeutralNotice(
              title: 'Query nao resolvida',
              description:
                  'O widget trouxe queryDefinitionId, mas a query nao foi carregada pelo contrato atual.',
            )
          else ...[
            const SizedBox(height: DelfosSpacing.xs),
            CatalogDetailRow(
              label: 'Query',
              value: sanitizeDeclarativeText(query!.name),
            ),
            CatalogDetailRow(
              label: 'Query key',
              value: sanitizeDeclarativeText(query.queryKey),
              monospace: true,
            ),
            CatalogDetailRow(label: 'Tipo', value: query.type),
            CatalogDetailRow(
              label: 'Dataset ID',
              value: sanitizeDeclarativeText(query.datasetId),
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Dataset key',
              value: dataset == null
                  ? null
                  : sanitizeDeclarativeText(dataset.datasetKey),
              monospace: true,
            ),
            CatalogDetailRow(
              label: 'Dataset',
              value: dataset == null
                  ? 'Nao resolvido'
                  : sanitizeDeclarativeText(dataset.name),
            ),
            CatalogDetailRow(
              label: 'Mapeamentos',
              value: readiness == null
                  ? 'Nao carregado'
                  : '${readiness.activeMappingCount} active de ${readiness.mappings.length}',
            ),
            CatalogDetailRow(label: 'Criado em', value: query.createdAt),
            CatalogDetailRow(label: 'Atualizado em', value: query.updatedAt),
            const SizedBox(height: DelfosSpacing.sm),
            Wrap(
              spacing: DelfosSpacing.sm,
              runSpacing: DelfosSpacing.sm,
              children: [
                DelfosButton(
                  label: 'Abrir Query Definitions',
                  icon: Icons.manage_search_outlined,
                  variant: DelfosButtonVariant.secondary,
                  onPressed: () => context.go(AppRoutes.queryDefinitions.path),
                ),
                DelfosButton(
                  label: 'Abrir Datasets',
                  icon: Icons.dataset_outlined,
                  variant: DelfosButtonVariant.secondary,
                  onPressed: () => context.go(AppRoutes.datasets.path),
                ),
                if (dataset != null)
                  DelfosButton(
                    label: 'Abrir De-Para',
                    icon: Icons.open_in_new,
                    variant: DelfosButtonVariant.secondary,
                    onPressed: () => context.go(
                      Uri(
                        path: AppRoutes.fieldMappings.path,
                        queryParameters: {'datasetKey': dataset.datasetKey},
                      ).toString(),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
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

String _labelOrFallback(String value, String fallback) {
  final safe = sanitizeDeclarativeText(value);
  return safe == '-' ? fallback : safe;
}
