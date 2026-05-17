import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../semantic/governance_status_badge.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

class _StatusExplanation {
  const _StatusExplanation({
    required this.meaning,
    required this.risk,
    required this.recommendation,
    required this.tone,
  });

  final String meaning;
  final String risk;
  final String recommendation;

  /// Tone key used for surface/foreground resolution.
  final String tone;
}

const _explanations = <String, _StatusExplanation>{
  'draft': _StatusExplanation(
    meaning: 'Em elaboração. Não verificada.',
    risk: 'Pode conter erros.',
    recommendation: 'Finalize e solicite revisão.',
    tone: 'warning',
  ),
  'review': _StatusExplanation(
    meaning: 'Aguardando revisão.',
    risk: 'Não aprovado.',
    recommendation: 'Aguarde aprovação.',
    tone: 'warning',
  ),
  'verified': _StatusExplanation(
    meaning: 'Verificado por responsável.',
    risk: 'Baixo, mas não certificado.',
    recommendation: 'Avalie certificação.',
    tone: 'success',
  ),
  'certified': _StatusExplanation(
    meaning: 'Certificado oficialmente.',
    risk: 'Mínimo.',
    recommendation: 'Use como fonte confiável.',
    tone: 'success',
  ),
  'active': _StatusExplanation(
    meaning: 'Ativo e disponível.',
    risk: 'Verificar governança.',
    recommendation: 'Avalie descrição e qualidade.',
    tone: 'success',
  ),
  'inactive': _StatusExplanation(
    meaning: 'Temporariamente desativado.',
    risk: 'Não disponível.',
    recommendation: 'Reative ou arquive.',
    tone: 'neutral',
  ),
  'deprecated': _StatusExplanation(
    meaning: 'Não recomendado.',
    risk: 'Alto. Dependências podem quebrar.',
    recommendation: 'Migre para alternativa.',
    tone: 'danger',
  ),
  'archived': _StatusExplanation(
    meaning: 'Removido do uso ativo.',
    risk: 'Não deve ser usado.',
    recommendation: 'Apenas referência histórica.',
    tone: 'neutral',
  ),
};

// ---------------------------------------------------------------------------
// Color resolution — mirrors GovernanceStatusBadge / DelfosBadge pattern
// ---------------------------------------------------------------------------

Color _foreground(String tone, Brightness brightness) {
  final dark = brightness == Brightness.dark;

  return switch (tone) {
    'success' => dark ? DelfosColors.successDark : DelfosColors.success,
    'warning' => dark ? DelfosColors.warningDark : DelfosColors.warning,
    'danger' => dark ? DelfosColors.dangerDark : DelfosColors.danger,
    _ => dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
  };
}

Color _background(String tone, Brightness brightness) {
  final dark = brightness == Brightness.dark;

  return switch (tone) {
    'success' =>
      dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
    'warning' =>
      dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
    'danger' =>
      dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
    _ => dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
  };
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// Expandable help card that explains what a governance status means,
/// its associated risk, and a recommended action.
///
/// In [compact] mode, renders a single-line tooltip with the governance icon
/// and label; hovering reveals meaning and recommendation.
class GovernanceStatusHelp extends StatelessWidget {
  const GovernanceStatusHelp({
    required this.status,
    this.compact = false,
    super.key,
  });

  final String status;
  final bool compact;

  // -------------------------------------------------------------------------
  // Detail row (normal mode)
  // -------------------------------------------------------------------------

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: DelfosSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: DelfosSpacing.xxs),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label ',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Normal (expanded) build
  // -------------------------------------------------------------------------

  Widget _buildNormal(BuildContext context) {
    final key = status.toLowerCase();
    final explanation = _explanations[key];
    if (explanation == null) return const SizedBox.shrink();

    final brightness = Theme.of(context).brightness;
    final fg = _foreground(explanation.tone, brightness);
    final bg = _background(explanation.tone, brightness);
    final dark = brightness == Brightness.dark;
    final textColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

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
          Row(
            children: [
              Icon(
                GovernanceStatusBadge.iconFor(status),
                size: DelfosIconSizes.sm,
                color: fg,
              ),
              const SizedBox(width: DelfosSpacing.xxs),
              Flexible(
                child: Text(
                  GovernanceStatusBadge.labelFor(status),
                  style: TextStyle(
                    color: fg,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),
          _detailRow(
            icon: Icons.info_outline,
            label: 'Significado:',
            value: explanation.meaning,
            iconColor: fg,
            textColor: textColor,
          ),
          _detailRow(
            icon: Icons.warning_amber,
            label: 'Risco:',
            value: explanation.risk,
            iconColor: fg,
            textColor: textColor,
          ),
          _detailRow(
            icon: Icons.lightbulb_outline,
            label: 'Recomendação:',
            value: explanation.recommendation,
            iconColor: fg,
            textColor: textColor,
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Compact (tooltip) build
  // -------------------------------------------------------------------------

  Widget _buildCompact(BuildContext context) {
    final key = status.toLowerCase();
    final explanation = _explanations[key];
    if (explanation == null) return const SizedBox.shrink();

    final brightness = Theme.of(context).brightness;
    final fg = _foreground(explanation.tone, brightness);

    final tooltipMessage =
        '${explanation.meaning} — ${explanation.recommendation}';

    return Tooltip(
      message: tooltipMessage,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            GovernanceStatusBadge.iconFor(status),
            size: DelfosIconSizes.xs,
            color: fg,
          ),
          const SizedBox(width: DelfosSpacing.xxs),
          Text(
            GovernanceStatusBadge.labelFor(status),
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompact(context);
    return _buildNormal(context);
  }
}
