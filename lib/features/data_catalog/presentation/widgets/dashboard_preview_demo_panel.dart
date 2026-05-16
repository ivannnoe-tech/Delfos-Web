// Dashboard preview demo panel widgets. The pure section-grouping logic lives
// in the `dashboard_preview_section_grouping.dart` part so this file keeps
// only UI and stays within the size guideline.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/data_catalog_providers.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import 'dashboard_preview_widget_card.dart';

part 'dashboard_preview_section_grouping.dart';

class DashboardPreviewDemoPanel extends StatelessWidget {
  const DashboardPreviewDemoPanel({
    required this.definition,
    super.key,
  });

  final DashboardDefinition definition;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DelfosSpacing.xs),
      child: DelfosButton(
        label: 'Abrir preview em tela cheia',
        icon: Icons.open_in_full,
        onPressed: () {
          context.go(AppRoutes.dashboardDefinitionPreviewPath(definition.id));
        },
        variant: DelfosButtonVariant.secondary,
      ),
    );
  }
}

class DashboardPreviewContent extends ConsumerWidget {
  const DashboardPreviewContent({
    required this.dashboardDefinitionId,
    super.key,
  });

  final String dashboardDefinitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final definitions = ref.watch(dashboardDefinitionsProvider);
    final preview = ref.watch(
      dashboardPreviewFamilyProvider(dashboardDefinitionId),
    );
    final definition = _findDefinition(
      definitions.valueOrNull,
      dashboardDefinitionId,
    );

    return preview.when(
      loading: () => const DelfosLoadingState(
        message: 'Carregando preview demo do dashboard',
      ),
      error: (error, _) => _PreviewErrorState(error: error),
      data: (result) => _DashboardPreviewResult(
        result: result,
        definition: definition,
      ),
    );
  }
}

class _PreviewErrorState extends StatelessWidget {
  const _PreviewErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    if (error is AppError) {
      final appError = error as AppError;
      if (appError.type == AppErrorType.configurationIncomplete) {
        return DelfosConfigurationState(description: appError.message);
      }

      return DelfosErrorState(
        title: 'Não foi possível gerar o preview demo.',
        description: appError.message,
        requestId: appError.requestId,
        correlationId: appError.correlationId,
      );
    }

    return const DelfosErrorState(
      title: 'Não foi possível gerar o preview demo.',
      description: 'Tente novamente em instantes.',
    );
  }
}

class _DashboardPreviewResult extends StatelessWidget {
  const _DashboardPreviewResult({
    required this.result,
    required this.definition,
  });

  final DashboardPreviewResult result;
  final DashboardDefinition? definition;

  @override
  Widget build(BuildContext context) {
    final sections = _buildSectionGroups(
      definition: definition,
      widgets: result.widgets,
    );
    final widgetsCount = _readMetaInt(result.meta, 'widgetsCount') ??
        _readMetaInt(result.meta, 'widgetCount') ??
        result.widgets.length;
    final readyWidgetsCount = _readMetaInt(result.meta, 'readyWidgetsCount') ??
        result.widgets.where((widget) => widget.status == 'ready').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PreviewHeader(
          mode: result.mode,
          dashboardKey: result.dashboardKey,
          dashboardTitle: _dashboardTitle(result, definition),
          generatedAt: result.generatedAt,
          sectionsCount: sections.length,
          widgetsCount: widgetsCount,
          readyWidgetsCount: readyWidgetsCount,
        ),
        const SizedBox(height: DelfosSpacing.md),
        if (result.widgets.isEmpty)
          const DelfosEmptyState(
            title: 'Nenhum widget gerado no preview demo.',
            description:
                'A API retornou o dashboard demo sem widgets renderizáveis.',
          )
        else
          _SectionList(sections: sections),
      ],
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader({
    required this.mode,
    required this.dashboardKey,
    required this.dashboardTitle,
    required this.generatedAt,
    required this.sectionsCount,
    required this.widgetsCount,
    required this.readyWidgetsCount,
  });

  final String mode;
  final String dashboardKey;
  final String dashboardTitle;
  final String generatedAt;
  final int sectionsCount;
  final int widgetsCount;
  final int readyWidgetsCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DelfosCard(
      title: dashboardTitle,
      trailing: CatalogBadge(
        label: 'mode=$mode',
        tone: CatalogBadgeTone.info,
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview Demo',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DelfosSpacing.sm),
            decoration: BoxDecoration(
              color: colors.tertiaryContainer.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Text(
              'Dados demonstrativos gerados pela API para preview. '
              'Não representam dados operacionais reais.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.sm,
            children: [
              _PreviewStat(label: 'Seções', value: '$sectionsCount'),
              _PreviewStat(label: 'Gerado em', value: generatedAt),
              _PreviewStat(
                label: 'Widgets ready',
                value: '$readyWidgetsCount / $widgetsCount',
              ),
              _PreviewStat(label: 'Dashboard key', value: dashboardKey),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionList extends StatelessWidget {
  const _SectionList({required this.sections});

  final List<_PreviewSectionGroup> sections;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < sections.length; index += 1) ...[
          _PreviewSection(group: sections[index]),
          if (index < sections.length - 1)
            const SizedBox(height: DelfosSpacing.xl),
        ],
      ],
    );
  }
}

class _PreviewSection extends StatelessWidget {
  const _PreviewSection({required this.group});

  final _PreviewSectionGroup group;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return KeyedSubtree(
      key: ValueKey('dashboard-preview-section-${group.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          if (group.description != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              group.description!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
          if (group.metadata.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Theme(
              data: Theme.of(context).copyWith(
                dividerColor:
                    Theme.of(context).dividerColor.withValues(alpha: 0),
              ),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: const Text('Detalhes da seção'),
                children: [
                  CatalogMetadataBlock(
                    values: sanitizeDeclarativeMetadata(group.metadata),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: DelfosSpacing.md),
          if (group.widgets.isEmpty)
            const DelfosEmptyState(
              title: 'Nenhum widget nesta seção.',
              description:
                  'A estrutura declarativa desta seção não possui widgets no preview demo.',
            )
          else
            _WidgetGrid(widgets: group.widgets),
        ],
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  const _PreviewStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minWidth: 180),
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.sm,
        vertical: DelfosSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xxs),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _WidgetGrid extends StatelessWidget {
  const _WidgetGrid({required this.widgets});

  final List<DashboardPreviewWidget> widgets;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnCount(constraints.maxWidth);
        final width =
            (constraints.maxWidth - (DelfosSpacing.md * (columns - 1))) /
                columns;

        return Wrap(
          spacing: DelfosSpacing.md,
          runSpacing: DelfosSpacing.md,
          children: [
            for (final widget in widgets)
              SizedBox(
                width: width,
                child: DashboardPreviewWidgetCard(widget: widget),
              ),
          ],
        );
      },
    );
  }
}
