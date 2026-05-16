// Size note: this widget file is above the 500-line guideline (see
// CLAUDE.md / AGENTS.md). Breaking it into smaller widgets is deferred to a
// dedicated, test-driven refactor that keeps the readiness behavior
// unchanged.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/dashboard_definition_readiness_provider.dart';
import '../../domain/dashboard_definition.dart';

class DashboardDefinitionReadinessBlock extends ConsumerWidget {
  const DashboardDefinitionReadinessBlock({
    required this.definition,
    super.key,
  });

  final DashboardDefinition definition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readiness =
        ref.watch(dashboardDefinitionReadinessProvider(definition));

    return readiness.when(
      loading: () => const _InlineLoading(
        message: 'Verificando queries e prontidao declarativa',
      ),
      error: (error, _) => _InlineError(
        error: error,
        title: 'Nao foi possivel verificar a prontidao do dashboard',
        onRetry: () => ref.invalidate(
          dashboardDefinitionReadinessProvider(definition),
        ),
      ),
      data: (state) => _ReadinessContent(state: state),
    );
  }
}

class _ReadinessContent extends StatelessWidget {
  const _ReadinessContent({required this.state});

  final DashboardDefinitionReadiness state;

  @override
  Widget build(BuildContext context) {
    final mappingTone = state.totalMappingCount == 0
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
              label: 'Dashboard declarativo',
              tone: CatalogBadgeTone.info,
            ),
            const CatalogBadge(
              label: 'Preview demonstrativo',
              tone: CatalogBadgeTone.warning,
            ),
            CatalogBadge(
              label:
                  countLabel(state.widgetsWithQueryCount, 'query', 'queries'),
              tone: state.widgetsWithQueryCount > 0
                  ? CatalogBadgeTone.success
                  : CatalogBadgeTone.neutral,
            ),
            CatalogBadge(
              label: countLabel(state.totalMappingCount, 'mapping', 'mappings'),
              tone: mappingTone,
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        _ReadinessItem(
          label: 'Dashboard possui secoes',
          value: state.hasSections
              ? '${state.sectionCount} secoes declaradas.'
              : 'Nenhuma secao declarada no contrato carregado.',
          tone: state.hasSections
              ? CatalogBadgeTone.success
              : CatalogBadgeTone.neutral,
        ),
        _ReadinessItem(
          label: 'Dashboard possui widgets',
          value: state.hasWidgets
              ? '${state.widgetCount} widgets declarados.'
              : 'Nenhum widget declarado no contrato carregado.',
          tone: state.hasWidgets
              ? CatalogBadgeTone.success
              : CatalogBadgeTone.neutral,
        ),
        _ReadinessItem(
          label: 'Widgets possuem query',
          value:
              '${state.widgetsWithQueryCount} de ${state.widgetCount} widgets com queryDefinitionId.',
          tone: state.widgetsWithQueryCount == state.widgetCount &&
                  state.widgetCount > 0
              ? CatalogBadgeTone.success
              : CatalogBadgeTone.warning,
        ),
        _ReadinessItem(
          label: 'Queries possuem dataset',
          value:
              '${state.queriesWithDatasetCount} de ${state.resolvedQueryCount} queries com dataset resolvido.',
          tone: state.queriesWithDatasetCount == state.resolvedQueryCount &&
                  state.resolvedQueryCount > 0
              ? CatalogBadgeTone.success
              : CatalogBadgeTone.neutral,
        ),
        _ReadinessItem(
          label: 'Datasets possuem De-Para',
          value:
              '${state.datasetsWithMappingsCount} datasets com mapeamentos declarados.',
          tone: mappingTone,
        ),
        _ReadinessItem(
          label: 'Mapeamentos incompletos',
          value: state.totalMappingCount == 0
              ? 'Nao inferivel sem mapeamentos retornados.'
              : '${state.incompleteMappingCount} com status diferente de active.',
          tone: state.hasIncompleteMappings
              ? CatalogBadgeTone.warning
              : CatalogBadgeTone.neutral,
        ),
        const _ReadinessItem(
          label: 'Runtime real',
          value:
              'Runtime real sera fase futura. Esta tela nao executa query, sync, ingestao ou conector.',
          tone: CatalogBadgeTone.neutral,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        const _NeutralNotice(
          title: 'Validacao contra fonte real indisponivel',
          description:
              'Queries, datasets e mapeamentos ainda nao foram validados contra fonte real. Este status indica apenas prontidao foundation/declarativa.',
        ),
        const SizedBox(height: DelfosSpacing.md),
        _DashboardActions(definition: state.definition),
        const SizedBox(height: DelfosSpacing.md),
        if (state.widgets.isEmpty)
          const _NeutralNotice(
            title: 'Sem widgets declarados',
            description:
                'O contrato carregado nao trouxe widgets para relacionar com query definitions.',
          )
        else
          Column(
            children: [
              for (final widget in state.widgets)
                Padding(
                  padding: const EdgeInsets.only(bottom: DelfosSpacing.sm),
                  child: _WidgetReadinessCard(state: widget),
                ),
            ],
          ),
      ],
    );
  }
}

class _DashboardActions extends StatelessWidget {
  const _DashboardActions({required this.definition});

  final DashboardDefinition definition;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DelfosSpacing.sm,
      runSpacing: DelfosSpacing.sm,
      children: [
        DelfosButton(
          label: 'Abrir preview demo',
          icon: Icons.open_in_full,
          variant: DelfosButtonVariant.secondary,
          onPressed: () => context.go(
            AppRoutes.dashboardDefinitionPreviewPath(definition.id),
          ),
        ),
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
      ],
    );
  }
}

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
