import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Single step in a declarative lineage flow.
class LineageStep {
  final String label;
  final IconData icon;
  final bool isActive;
  final String? sublabel;

  const LineageStep({
    required this.label,
    required this.icon,
    this.isActive = false,
    this.sublabel,
  });
}

/// Mini lineage timeline showing the declarative flow:
/// dataset -> field mappings -> query definition -> dashboard/report.
///
/// Supports a normal horizontal layout and a [compact] chip row that wraps
/// on overflow.
class SemanticLineageView extends StatelessWidget {
  const SemanticLineageView({
    required this.steps,
    this.compact = false,
    super.key,
  });

  /// Ordered list of lineage steps.
  final List<LineageStep> steps;

  /// When `true`, renders a compact chip row with arrow separators
  /// instead of the full circle-connector layout.
  final bool compact;

  // ---------------------------------------------------------------------------
  // Static factory
  // ---------------------------------------------------------------------------

  /// Pre-built lineage for a dataset entity.
  static List<LineageStep> forDataset({
    required String datasetName,
    required int fieldMappingCount,
    required int queryCount,
    required int dashboardCount,
  }) =>
      [
        LineageStep(
          label: 'Dataset',
          icon: Icons.storage,
          isActive: true,
          sublabel: datasetName,
        ),
        LineageStep(
          label: 'Mapeamentos',
          icon: Icons.swap_horiz,
          isActive: fieldMappingCount > 0,
          sublabel: '$fieldMappingCount campos',
        ),
        LineageStep(
          label: 'Consultas',
          icon: Icons.query_stats,
          isActive: queryCount > 0,
          sublabel: '$queryCount definições',
        ),
        LineageStep(
          label: 'Dashboards',
          icon: Icons.dashboard,
          isActive: dashboardCount > 0,
          sublabel: '$dashboardCount painéis',
        ),
      ];

  // ---------------------------------------------------------------------------
  // Color helpers
  // ---------------------------------------------------------------------------

  static Color _primaryColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.primaryDark
          : DelfosColors.primary;

  static Color _mutedColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.darkMutedText
          : DelfosColors.lightMutedText;

  static Color _surfaceMuted(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.darkSurfaceMuted
          : DelfosColors.lightSurfaceMuted;

  static Color _borderColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.darkBorder
          : DelfosColors.lightBorder;

  // ---------------------------------------------------------------------------
  // Build — compact mode
  // ---------------------------------------------------------------------------

  Widget _buildCompact(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = _primaryColor(brightness);
    final muted = _mutedColor(brightness);
    final surfMuted = _surfaceMuted(brightness);

    final children = <Widget>[];

    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      final fg = step.isActive ? primary : muted;
      final bg = step.isActive
          ? primary.withValues(alpha: 0.12)
          : surfMuted;

      children.add(
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.xs,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(step.icon, size: DelfosIconSizes.xs, color: fg),
              const SizedBox(width: 4),
              Text(
                step.label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      );

      if (i < steps.length - 1) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              Icons.arrow_forward,
              size: 12,
              color: muted,
            ),
          ),
        );
      }
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 0,
      runSpacing: DelfosSpacing.xxs,
      children: children,
    );
  }

  // ---------------------------------------------------------------------------
  // Build — normal mode
  // ---------------------------------------------------------------------------

  Widget _buildNormal(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = _primaryColor(brightness);
    final muted = _mutedColor(brightness);
    final surfMuted = _surfaceMuted(brightness);
    final border = _borderColor(brightness);

    final children = <Widget>[];

    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      final isActive = step.isActive;

      // Connector line before the step (except the first)
      if (i > 0) {
        final prevActive = steps[i - 1].isActive;
        final connectorActive = prevActive && isActive;

        children.add(
          Expanded(
            child: Container(
              height: 2,
              color: connectorActive
                  ? primary
                  : border.withValues(alpha: 0.3),
            ),
          ),
        );
      }

      // Step column
      final circleBg = isActive ? primary : surfMuted;
      final iconColor = isActive ? Colors.white : muted;
      final labelColor = isActive ? primary : muted;

      children.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: circleBg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(step.icon, size: DelfosIconSizes.xs, color: iconColor),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              step.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
            if (step.sublabel != null)
              Text(
                step.sublabel!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: muted,
                ),
              ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    return compact ? _buildCompact(context) : _buildNormal(context);
  }
}
