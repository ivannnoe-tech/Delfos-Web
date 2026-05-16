// Dashboard definition readiness block: orchestrating widgets. The leaf
// presentational widgets (cards, notices, inline states) live in the
// `dashboard_definition_readiness_cards.dart` part so this file stays within
// the size guideline.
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

part 'dashboard_definition_readiness_cards.dart';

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
