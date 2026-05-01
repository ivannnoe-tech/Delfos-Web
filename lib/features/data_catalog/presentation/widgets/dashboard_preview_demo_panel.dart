import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/data_catalog_providers.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import 'dashboard_preview_widget_card.dart';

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
    final preview = ref.watch(
      dashboardPreviewFamilyProvider(dashboardDefinitionId),
    );

    return preview.when(
      loading: () => const DelfosLoadingState(
        message: 'Carregando preview demo do dashboard',
      ),
      error: (error, _) => _PreviewErrorState(error: error),
      data: (result) => _DashboardPreviewResult(result: result),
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
  const _DashboardPreviewResult({required this.result});

  final DashboardPreviewResult result;

  @override
  Widget build(BuildContext context) {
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
          generatedAt: result.generatedAt,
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
          _WidgetGrid(widgets: result.widgets),
      ],
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader({
    required this.mode,
    required this.dashboardKey,
    required this.generatedAt,
    required this.widgetsCount,
    required this.readyWidgetsCount,
  });

  final String mode;
  final String dashboardKey;
  final String generatedAt;
  final int widgetsCount;
  final int readyWidgetsCount;

  @override
  Widget build(BuildContext context) {
    return DelfosCard(
      title: 'Dashboard Preview Demo',
      trailing: CatalogBadge(
        label: 'mode=$mode',
        tone: CatalogBadgeTone.info,
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dados demonstrativos gerados em memória pela API. '
            'Não representam dados operacionais reais.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          CatalogDetailRow(
            label: 'Dashboard key',
            value: dashboardKey,
            monospace: true,
          ),
          CatalogDetailRow(label: 'Gerado em', value: generatedAt),
          CatalogDetailRow(label: 'Widgets', value: '$widgetsCount'),
          CatalogDetailRow(label: 'Widgets ready', value: '$readyWidgetsCount'),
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
        final useTwoColumns = constraints.maxWidth >= 760;
        final width = useTwoColumns
            ? (constraints.maxWidth - DelfosSpacing.md) / 2
            : constraints.maxWidth;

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

int? _readMetaInt(Map<String, Object?> meta, String key) {
  final value = meta[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}
