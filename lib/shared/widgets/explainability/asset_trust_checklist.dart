import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

class TrustCriterion {
  const TrustCriterion({
    required this.label,
    required this.met,
    this.explanation,
  });

  final String label;
  final bool met;
  final String? explanation;
}

enum TrustLevel { weak, fair, good, strong }

// ---------------------------------------------------------------------------
// Trust level visual mapping
// ---------------------------------------------------------------------------

class _TrustMapping {
  const _TrustMapping(this.label, this.tone, this.icon);
  final String label;
  final String tone;
  final IconData icon;
}

const _trustMap = <TrustLevel, _TrustMapping>{
  TrustLevel.weak: _TrustMapping('Confiança fraca', 'danger', Icons.shield_outlined),
  TrustLevel.fair: _TrustMapping('Confiança razoável', 'warning', Icons.shield),
  TrustLevel.good: _TrustMapping('Confiança boa', 'info', Icons.verified_user_outlined),
  TrustLevel.strong: _TrustMapping('Confiança forte', 'success', Icons.verified_user),
};

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// "Por que confiar?" — visual trust checklist with qualitative score.
///
/// Renders a container showing how many trust criteria an asset meets,
/// a generated explanation, and (unless [compact]) a per-criterion checklist.
class AssetTrustChecklist extends StatelessWidget {
  const AssetTrustChecklist({
    required this.criteria,
    required this.assetName,
    this.compact = false,
    super.key,
  });

  final List<TrustCriterion> criteria;
  final String assetName;
  final bool compact;

  // -------------------------------------------------------------------------
  // Static factories
  // -------------------------------------------------------------------------

  static List<TrustCriterion> forDataset({
    String? description,
    required String status,
    required int fieldCount,
    required List<String> tags,
    String? connectionId,
  }) => [
        TrustCriterion(label: 'Descrição definida', met: description != null && description.isNotEmpty),
        TrustCriterion(label: 'Status ativo', met: status == 'active'),
        TrustCriterion(label: 'Campos declarados', met: fieldCount > 0),
        TrustCriterion(label: 'Tags definidas', met: tags.isNotEmpty),
        TrustCriterion(label: 'Conexão configurada', met: connectionId != null),
        TrustCriterion(label: 'Não deprecado', met: status != 'deprecated' && status != 'archived'),
      ];

  static List<TrustCriterion> forQuery({
    String? description,
    required String status,
    required int metricCount,
    required int dimensionCount,
    required String datasetId,
    required List<String> tags,
  }) => [
        TrustCriterion(label: 'Descrição definida', met: description != null && description.isNotEmpty),
        TrustCriterion(label: 'Status ativo', met: status == 'active'),
        TrustCriterion(label: 'Métricas declaradas', met: metricCount > 0),
        TrustCriterion(label: 'Dimensões declaradas', met: dimensionCount > 0),
        TrustCriterion(label: 'Dataset vinculado', met: datasetId.isNotEmpty),
        TrustCriterion(label: 'Tags definidas', met: tags.isNotEmpty),
        TrustCriterion(label: 'Não deprecado', met: status != 'deprecated' && status != 'archived'),
      ];

  // -------------------------------------------------------------------------
  // Trust level computation
  // -------------------------------------------------------------------------

  static TrustLevel levelFor(List<TrustCriterion> criteria) {
    if (criteria.isEmpty) return TrustLevel.weak;
    final pct = criteria.where((c) => c.met).length / criteria.length;
    if (pct <= 0.25) return TrustLevel.weak;
    if (pct <= 0.50) return TrustLevel.fair;
    if (pct <= 0.75) return TrustLevel.good;
    return TrustLevel.strong;
  }

  // -------------------------------------------------------------------------
  // Color resolution — mirrors SemanticQualityIndicator pattern
  // -------------------------------------------------------------------------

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

  // -------------------------------------------------------------------------
  // Explanation text builder
  // -------------------------------------------------------------------------

  String _buildExplanation() {
    final metCount = criteria.where((c) => c.met).length;
    final unmetLabels = criteria.where((c) => !c.met).toList();

    final buffer = StringBuffer(
      '$assetName possui $metCount de ${criteria.length} '
      'critérios de confiança.',
    );

    if (unmetLabels.isNotEmpty) {
      final pending = unmetLabels
          .take(3)
          .map((c) => c.label.toLowerCase())
          .join(', ');
      buffer.write(' Pendente: $pending.');
    }

    return buffer.toString();
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final level = levelFor(criteria);
    final mapping = _trustMap[level]!;

    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final surfaceColor =
        dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final borderColor =
        dark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final checkColor =
        dark ? DelfosColors.successDark : DelfosColors.success;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row
          Row(
            children: [
              Icon(mapping.icon, size: DelfosIconSizes.md, color: fg),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  'Por que confiar?',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DelfosSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(DelfosRadius.sm),
                ),
                child: Text(
                  mapping.label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),

          // Generated explanation
          Text(
            _buildExplanation(),
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),

          // Checklist rows (hidden in compact mode)
          if (!compact) ...[
            const SizedBox(height: DelfosSpacing.sm),
            for (final c in criteria)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    Icon(
                      c.met ? Icons.check_circle : Icons.cancel,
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
                    if (c.explanation != null)
                      Tooltip(
                        message: c.explanation!,
                        child: Icon(
                          Icons.info_outline,
                          size: DelfosIconSizes.xs,
                          color: mutedColor,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
