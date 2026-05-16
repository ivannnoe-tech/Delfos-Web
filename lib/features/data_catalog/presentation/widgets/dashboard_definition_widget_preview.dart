import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_widget_state.dart';

class DashboardDefinitionWidgetPreview extends StatelessWidget {
  const DashboardDefinitionWidgetPreview({
    required this.state,
    super.key,
  });

  final DashboardWidgetFormState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = sanitizeDeclarativeText(state.titleController.text);
    final presetLabel = dashboardDefinitionWidgetPresetLabel(state.preset);

    // Preview stage aligned with the canonical reference `.preview-stage`
    // (`docs/visual-reference/delfos-app.html`): a muted-surface stage with
    // an uppercase label row and the visual preview on an inner surface.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: DelfosShellColors.mutedSurface(theme.brightness),
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'PREVIEW',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: DelfosTypography.labelWeight,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              CatalogBadge(
                label: presetLabel,
                tone: typeTone(state.type),
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Container(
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
                  children: const [
                    CatalogBadge(
                      label: 'Widget declarativo',
                      tone: CatalogBadgeTone.info,
                      compact: true,
                    ),
                    CatalogBadge(
                      label: 'Preview visual',
                      tone: CatalogBadgeTone.warning,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.sm),
                Text(
                  title == '-' ? 'Widget sem titulo' : title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.labelWeight,
                  ),
                ),
                const SizedBox(height: DelfosSpacing.sm),
                _PreviewBody(state: state),
              ],
            ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            'Preview visual nao representa dado real. Nao executa query real. Runtime sera fase futura.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewBody extends StatelessWidget {
  const _PreviewBody({required this.state});

  final DashboardWidgetFormState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.preset) {
      'kpi' => const _KpiPreview(),
      'table' => const _TablePreview(),
      'ranking' => const _RankingPreview(),
      'text_info' =>
        _TextPreview(description: state.descriptionController.text),
      _ => _ChartPreview(chartType: state.chartType),
    };
  }
}

class _KpiPreview extends StatelessWidget {
  const _KpiPreview();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KPI demo',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Text(
          '123,4',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: DelfosTypography.titleWeight,
              ),
        ),
      ],
    );
  }
}

class _ChartPreview extends StatelessWidget {
  const _ChartPreview({required this.chartType});

  final String? chartType;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bars = chartType == 'line'
        ? const [0.25, 0.55, 0.42, 0.75]
        : const [0.45, 0.72, 0.34, 0.62];
    return SizedBox(
      height: 72,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final value in bars) ...[
            Expanded(
              child: FractionallySizedBox(
                heightFactor: value,
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(DelfosRadius.sm),
                  ),
                ),
              ),
            ),
            const SizedBox(width: DelfosSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _TablePreview extends StatelessWidget {
  const _TablePreview();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (var index = 0; index < 3; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
            child: Row(
              children: [
                Expanded(child: _Line(color: colors.outlineVariant)),
                const SizedBox(width: DelfosSpacing.sm),
                SizedBox(width: 64, child: _Line(color: colors.outlineVariant)),
              ],
            ),
          ),
      ],
    );
  }
}

class _RankingPreview extends StatelessWidget {
  const _RankingPreview();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final value in const [0.86, 0.64, 0.48])
          Padding(
            padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '#${const [0.86, 0.64, 0.48].indexOf(value) + 1}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                Expanded(
                  child: FractionallySizedBox(
                    widthFactor: value,
                    alignment: Alignment.centerLeft,
                    child: _Line(color: colors.primary.withValues(alpha: 0.34)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TextPreview extends StatelessWidget {
  const _TextPreview({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final value = sanitizeDeclarativeText(description);
    return Text(
      value == '-' ? 'Texto informativo declarativo.' : value,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
    );
  }
}
