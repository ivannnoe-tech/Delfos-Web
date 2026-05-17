import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Single criterion used by [SemanticQualityIndicator] to compute quality.
class QualityCriterion {
  final String label;
  final bool met;
  const QualityCriterion({required this.label, required this.met});
}

/// Discrete quality level derived from the percentage of met criteria.
enum SemanticQualityLevel { weak, fair, good, strong }

// ---------------------------------------------------------------------------
// Quality level visual mapping
// ---------------------------------------------------------------------------

class _LevelMapping {
  const _LevelMapping({
    required this.label,
    required this.tone,
    required this.icon,
  });

  final String label;
  final String tone;
  final IconData icon;
}

const _levelMap = <SemanticQualityLevel, _LevelMapping>{
  SemanticQualityLevel.weak: _LevelMapping(
    label: 'Fraco',
    tone: 'danger',
    icon: Icons.signal_cellular_alt_1_bar,
  ),
  SemanticQualityLevel.fair: _LevelMapping(
    label: 'Regular',
    tone: 'warning',
    icon: Icons.signal_cellular_alt_2_bar,
  ),
  SemanticQualityLevel.good: _LevelMapping(
    label: 'Bom',
    tone: 'info',
    icon: Icons.signal_cellular_alt,
  ),
  SemanticQualityLevel.strong: _LevelMapping(
    label: 'Forte',
    tone: 'success',
    icon: Icons.signal_cellular_alt,
  ),
};

/// Visual indicator of metadata completeness / semantic quality.
///
/// Calculates quality from a list of [QualityCriterion] checks and renders
/// either a compact badge or an expanded checklist depending on
/// [showChecklist].
class SemanticQualityIndicator extends StatelessWidget {
  const SemanticQualityIndicator({
    required this.criteria,
    this.compact = false,
    this.showChecklist = false,
    super.key,
  });

  final List<QualityCriterion> criteria;
  final bool compact;
  final bool showChecklist;

  // ---------------------------------------------------------------------------
  // Static factory
  // ---------------------------------------------------------------------------

  /// Pre-built criteria list for dataset entities.
  static List<QualityCriterion> forDataset({
    required String name,
    String? description,
    required String status,
    required int fieldCount,
    required List<String> tags,
    String? createdBy,
  }) =>
      [
        QualityCriterion(label: 'Nome definido', met: name.isNotEmpty),
        QualityCriterion(
          label: 'Descricao preenchida',
          met: description != null && description.isNotEmpty,
        ),
        QualityCriterion(
          label: 'Status ativo',
          met: status == 'active' || status == 'certified',
        ),
        QualityCriterion(label: 'Campos declarados', met: fieldCount > 0),
        QualityCriterion(label: 'Tags definidas', met: tags.isNotEmpty),
        QualityCriterion(
          label: 'Responsavel definido',
          met: createdBy != null && createdBy.isNotEmpty,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Quality computation
  // ---------------------------------------------------------------------------

  static SemanticQualityLevel levelFor(List<QualityCriterion> criteria) {
    if (criteria.isEmpty) return SemanticQualityLevel.weak;
    final pct = criteria.where((c) => c.met).length / criteria.length;
    if (pct <= 0.25) return SemanticQualityLevel.weak;
    if (pct <= 0.50) return SemanticQualityLevel.fair;
    if (pct <= 0.75) return SemanticQualityLevel.good;
    return SemanticQualityLevel.strong;
  }

  // ---------------------------------------------------------------------------
  // Color resolution — mirrors GovernanceStatusBadge pattern
  // ---------------------------------------------------------------------------

  static Color _foreground(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      'success' => dark ? DelfosColors.successDark : DelfosColors.success,
      'warning' => dark ? DelfosColors.warningDark : DelfosColors.warning,
      'danger' => dark ? DelfosColors.dangerDark : DelfosColors.danger,
      'info' => dark ? DelfosColors.infoDark : DelfosColors.info,
      _ => dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _background(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      'success' =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      'warning' =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      'danger' =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      'info' =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      _ => dark
          ? DelfosColors.darkSurfaceMuted
          : DelfosColors.lightSurfaceMuted,
    };
  }

  // ---------------------------------------------------------------------------
  // Build helpers
  // ---------------------------------------------------------------------------

  String _tooltipText(int met, int total) {
    final buffer = StringBuffer();
    for (final c in criteria) {
      final mark = c.met ? '✓' : '✗';
      buffer.writeln('$mark ${c.label}');
    }
    return buffer.toString().trimRight();
  }

  Widget _buildChecklist(
    _LevelMapping mapping,
    int met,
    int total,
    Brightness brightness,
  ) {
    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);
    final dark = brightness == Brightness.dark;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final checkColor =
        dark ? DelfosColors.successDark : DelfosColors.success;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row
          Row(
            children: [
              Icon(mapping.icon, size: DelfosIconSizes.md, color: fg),
              const SizedBox(width: DelfosSpacing.xxs),
              Expanded(
                child: Text(
                  'Qualidade: ${mapping.label}',
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$met/$total',
                style: TextStyle(
                  color: fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),
          // Checklist rows
          for (final c in criteria)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Icon(
                    c.met ? Icons.check : Icons.close,
                    size: DelfosIconSizes.xs,
                    color: c.met ? checkColor : mutedColor,
                  ),
                  const SizedBox(width: DelfosSpacing.xxs),
                  Expanded(
                    child: Text(
                      c.label,
                      style: TextStyle(
                        color: c.met ? textColor : mutedColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompact(
    _LevelMapping mapping,
    int met,
    int total,
    Brightness brightness,
  ) {
    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);

    final badge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(mapping.icon, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Text(
            'Qualidade: ${mapping.label}',
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '$met/$total',
            style: TextStyle(
              color: fg,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    return Tooltip(
      message: _tooltipText(met, total),
      child: badge,
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final level = levelFor(criteria);
    final mapping = _levelMap[level]!;
    final met = criteria.where((c) => c.met).length;
    final total = criteria.length;
    final brightness = Theme.of(context).brightness;

    if (showChecklist) {
      return _buildChecklist(mapping, met, total, brightness);
    }

    return _buildCompact(mapping, met, total, brightness);
  }
}
