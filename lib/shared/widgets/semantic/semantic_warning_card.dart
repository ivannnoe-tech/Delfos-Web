import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Severity level for [SemanticWarningCard].
enum SemanticWarningSeverity { info, warning, critical }

// ---------------------------------------------------------------------------
// Severity visual mapping
// ---------------------------------------------------------------------------

class _SeverityMapping {
  const _SeverityMapping({
    required this.icon,
    required this.label,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String tone;
}

const _severityMap = <SemanticWarningSeverity, _SeverityMapping>{
  SemanticWarningSeverity.info: _SeverityMapping(
    icon: Icons.info_outline,
    label: 'Informacao',
    tone: 'info',
  ),
  SemanticWarningSeverity.warning: _SeverityMapping(
    icon: Icons.warning_amber,
    label: 'Atencao',
    tone: 'warning',
  ),
  SemanticWarningSeverity.critical: _SeverityMapping(
    icon: Icons.error_outline,
    label: 'Critico',
    tone: 'danger',
  ),
};

/// Contextual semantic warning with severity level.
///
/// Renders a tonal container with an accent left border, icon, message text,
/// and optional action hint. Adapts to light/dark themes via [DelfosColors].
class SemanticWarningCard extends StatelessWidget {
  const SemanticWarningCard({
    required this.message,
    required this.severity,
    this.action,
    this.compact = false,
    super.key,
  });

  final String message;
  final SemanticWarningSeverity severity;
  final String? action;
  final bool compact;

  // ---------------------------------------------------------------------------
  // Static factory
  // ---------------------------------------------------------------------------

  /// Pre-built warnings for common entity governance gaps.
  static List<SemanticWarningCard> forEntity({
    String? description,
    String? owner,
    required String status,
    required List<String> tags,
    bool hasSemanticType = true,
  }) {
    final warnings = <SemanticWarningCard>[];

    if (description == null || description.isEmpty) {
      warnings.add(
        const SemanticWarningCard(
          message: 'Definicao sem descricao.',
          severity: SemanticWarningSeverity.warning,
          action: 'Adicione uma descricao para melhorar a governanca.',
        ),
      );
    }
    if (owner == null || owner.isEmpty) {
      warnings.add(
        const SemanticWarningCard(
          message: 'Ativo sem responsavel definido.',
          severity: SemanticWarningSeverity.warning,
          action: 'Atribua um responsavel.',
        ),
      );
    }
    if (status == 'draft') {
      warnings.add(
        const SemanticWarningCard(
          message: 'Item em rascunho — nao verificado.',
          severity: SemanticWarningSeverity.info,
        ),
      );
    }
    if (status == 'deprecated') {
      warnings.add(
        const SemanticWarningCard(
          message: 'Item deprecado — evite novos usos.',
          severity: SemanticWarningSeverity.critical,
        ),
      );
    }
    if (!hasSemanticType) {
      warnings.add(
        const SemanticWarningCard(
          message: 'Campo sem tipo semantico definido.',
          severity: SemanticWarningSeverity.warning,
          action: 'Defina o tipo semantico para melhorar a analise.',
        ),
      );
    }

    return warnings;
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
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final mapping = _severityMap[severity]!;
    final brightness = Theme.of(context).brightness;
    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);
    final dark = brightness == Brightness.dark;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

    final effectivePadding = compact ? DelfosSpacing.xs : DelfosSpacing.sm;
    final effectiveIconSize =
        compact ? DelfosIconSizes.sm : DelfosIconSizes.md;
    final effectiveFontSize = compact ? 12.0 : 13.0;

    return Container(
      padding: EdgeInsets.all(effectivePadding),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        border: Border(
          left: BorderSide(color: fg, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(mapping.icon, size: effectiveIconSize, color: fg),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: fg,
                    fontSize: effectiveFontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    action!,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: compact ? 10.0 : 11.0,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
