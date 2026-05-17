import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_widget_state.dart';

/// Read-only visual grid preview of widget positions in a dashboard.
///
/// Renders each widget as a proportionally sized card inside a scrollable
/// container, colored by preset type. Widgets without position values are
/// listed in a separate "Sem posicao" section below the grid.
class DashboardGridPreview extends StatelessWidget {
  const DashboardGridPreview({
    required this.widgets,
    required this.columns,
    this.onWidgetTap,
    super.key,
  });

  final List<DashboardWidgetFormState> widgets;
  final int columns;
  final ValueChanged<DashboardWidgetFormState>? onWidgetTap;

  static const _cellHeight = 80.0;
  static const _maxGridHeight = 400.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (widgets.isEmpty) {
      return _EmptyState(theme: theme);
    }

    final positioned = <DashboardWidgetFormState>[];
    final unpositioned = <DashboardWidgetFormState>[];

    for (final w in widgets) {
      final hasPosition = w.xController.text.trim().isNotEmpty &&
          w.yController.text.trim().isNotEmpty;
      if (hasPosition) {
        positioned.add(w);
      } else {
        unpositioned.add(w);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview do grid',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(DelfosRadius.md),
            color: colors.surface,
          ),
          padding: const EdgeInsets.all(DelfosSpacing.md),
          child: positioned.isEmpty && unpositioned.isNotEmpty
              ? _UnpositionedSection(
                  widgets: unpositioned,
                  columns: columns,
                  onWidgetTap: onWidgetTap,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (positioned.isNotEmpty)
                      _PositionedGrid(
                        widgets: positioned,
                        columns: columns,
                        onWidgetTap: onWidgetTap,
                      ),
                    if (unpositioned.isNotEmpty) ...[
                      const SizedBox(height: DelfosSpacing.md),
                      _UnpositionedSection(
                        widgets: unpositioned,
                        columns: columns,
                        onWidgetTap: onWidgetTap,
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DelfosSpacing.lg),
      child: Center(
        child: Text(
          'Adicione widgets e defina posicoes para visualizar o grid.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _PositionedGrid extends StatelessWidget {
  const _PositionedGrid({
    required this.widgets,
    required this.columns,
    required this.onWidgetTap,
  });

  final List<DashboardWidgetFormState> widgets;
  final int columns;
  final ValueChanged<DashboardWidgetFormState>? onWidgetTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: DashboardGridPreview._maxGridHeight,
      ),
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            return Wrap(
              children: [
                for (final w in widgets)
                  SizedBox(
                    width: _widgetWidth(w, availableWidth),
                    height: _widgetHeight(w),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: _GridWidgetCard(
                        widget: w,
                        onTap: onWidgetTap,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _widgetWidth(DashboardWidgetFormState w, double available) {
    final cols = int.tryParse(w.colsController.text.trim()) ?? 3;
    final clamped = cols.clamp(1, columns);
    return (clamped / columns) * available;
  }

  double _widgetHeight(DashboardWidgetFormState w) {
    final rows = int.tryParse(w.rowsController.text.trim()) ?? 1;
    final clamped = rows.clamp(1, 12);
    return clamped * DashboardGridPreview._cellHeight;
  }
}

class _UnpositionedSection extends StatelessWidget {
  const _UnpositionedSection({
    required this.widgets,
    required this.columns,
    required this.onWidgetTap,
  });

  final List<DashboardWidgetFormState> widgets;
  final int columns;
  final ValueChanged<DashboardWidgetFormState>? onWidgetTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sem posicao',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: DelfosTypography.labelWeight,
          ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            for (final w in widgets)
              SizedBox(
                width: 160,
                height: DashboardGridPreview._cellHeight,
                child: _GridWidgetCard(widget: w, onTap: onWidgetTap),
              ),
          ],
        ),
      ],
    );
  }
}

class _GridWidgetCard extends StatefulWidget {
  const _GridWidgetCard({required this.widget, required this.onTap});

  final DashboardWidgetFormState widget;
  final ValueChanged<DashboardWidgetFormState>? onTap;

  @override
  State<_GridWidgetCard> createState() => _GridWidgetCardState();
}

class _GridWidgetCardState extends State<_GridWidgetCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final bg = _presetBackground(widget.widget.preset, dark);
    final title = widget.widget.titleController.text.trim().isNotEmpty
        ? widget.widget.titleController.text.trim()
        : widget.widget.keyController.text.trim();

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap != null
            ? () => widget.onTap!(widget.widget)
            : null,
        child: AnimatedContainer(
          duration: DelfosDurations.fast,
          curve: DelfosCurves.defaultCurve,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
            boxShadow: _hovered ? DelfosShadows.elevated : DelfosShadows.hairline,
          ),
          padding: const EdgeInsets.all(DelfosSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title.isEmpty ? '—' : title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: DelfosTypography.labelWeight,
                ),
              ),
              const SizedBox(height: DelfosSpacing.xxs),
              CatalogBadge(
                label: dashboardDefinitionWidgetPresetLabel(
                  widget.widget.preset,
                ),
                tone: _presetTone(widget.widget.preset),
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _presetBackground(String preset, bool dark) {
    return switch (preset) {
      'kpi' => dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      'chart' => dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      'table' => dark
          ? DelfosColors.darkSurfaceMuted
          : DelfosColors.lightSurfaceMuted,
      'ranking' => dark
          ? DelfosColors.purpleSurfaceDark
          : DelfosColors.purpleSurface,
      'text_info' => dark
          ? DelfosColors.darkSurfaceMuted
          : DelfosColors.lightSurfaceMuted,
      _ => dark ? DelfosColors.darkSurface : DelfosColors.lightSurface,
    };
  }

  static CatalogBadgeTone _presetTone(String preset) {
    return switch (preset) {
      'kpi' => CatalogBadgeTone.primary,
      'chart' => CatalogBadgeTone.info,
      'table' => CatalogBadgeTone.neutral,
      'ranking' => CatalogBadgeTone.warning,
      'text_info' => CatalogBadgeTone.neutral,
      _ => CatalogBadgeTone.neutral,
    };
  }
}
