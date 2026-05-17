import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

/// Severity level for a [SemanticRisk].
enum _RiskSeverity { info, warning, critical }

/// A semantic risk entry with title, explanation, severity, and optional
/// recommendation.
///
/// Instances are created exclusively via [SemanticRiskExplanation.forEntity].
class SemanticRisk {
  const SemanticRisk._({
    required this.title,
    required this.explanation,
    required _RiskSeverity severity,
    this.recommendation,
  }) : _severity = severity;

  final String title;
  final String explanation;
  final _RiskSeverity _severity;
  final String? recommendation;
}

// ---------------------------------------------------------------------------
// Severity visual mapping
// ---------------------------------------------------------------------------

IconData _iconFor(_RiskSeverity severity) {
  return switch (severity) {
    _RiskSeverity.info => Icons.info_outline,
    _RiskSeverity.warning => Icons.warning_amber,
    _RiskSeverity.critical => Icons.error_outline,
  };
}

Color _colorFor(_RiskSeverity severity, Brightness brightness) {
  final dark = brightness == Brightness.dark;

  return switch (severity) {
    _RiskSeverity.info => dark ? DelfosColors.infoDark : DelfosColors.info,
    _RiskSeverity.warning =>
      dark ? DelfosColors.warningDark : DelfosColors.warning,
    _RiskSeverity.critical =>
      dark ? DelfosColors.dangerDark : DelfosColors.danger,
  };
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// Displays a list of semantic risk warnings with detailed explanations,
/// color-coded by severity (info / warning / critical).
///
/// When [risks] is empty the widget renders nothing ([SizedBox.shrink]).
class SemanticRiskExplanation extends StatelessWidget {
  const SemanticRiskExplanation({
    required this.risks,
    this.compact = false,
    super.key,
  });

  final List<SemanticRisk> risks;
  final bool compact;

  // -------------------------------------------------------------------------
  // Static factory — evaluates common semantic risks for any entity
  // -------------------------------------------------------------------------

  static List<SemanticRisk> forEntity({
    String? description,
    required String status,
    required List<String> tags,
    bool hasSemanticType = true,
    bool hasOwner = false,
    bool hasLineage = true,
  }) {
    final risks = <SemanticRisk>[];

    if (!hasSemanticType) {
      risks.add(
        const SemanticRisk._(
          title: 'Tipo semântico ausente',
          explanation:
              'Campos sem tipo semântico podem gerar visualizações '
              'inadequadas e dificultar a análise automática.',
          severity: _RiskSeverity.warning,
          recommendation:
              'Defina tipos semânticos para melhorar a qualidade '
              'da análise.',
        ),
      );
    }

    if (description == null || description.isEmpty) {
      risks.add(
        const SemanticRisk._(
          title: 'Sem descrição',
          explanation:
              'A ausência de descrição reduz a reusabilidade '
              'e dificulta a governança do ativo.',
          severity: _RiskSeverity.warning,
          recommendation: 'Adicione uma descrição clara e objetiva.',
        ),
      );
    }

    if (!hasOwner) {
      risks.add(
        const SemanticRisk._(
          title: 'Responsável não definido',
          explanation:
              'Ativos sem responsável dificultam a governança '
              'e a resolução de problemas.',
          severity: _RiskSeverity.warning,
          recommendation: 'Atribua um responsável ao ativo.',
        ),
      );
    }

    if (status == 'deprecated') {
      risks.add(
        const SemanticRisk._(
          title: 'Ativo deprecado',
          explanation:
              'Este ativo não é recomendado para novos usos. '
              'Dependências existentes podem ser afetadas.',
          severity: _RiskSeverity.critical,
          recommendation: 'Migre para alternativa e remova dependências.',
        ),
      );
    }

    if (status == 'draft') {
      risks.add(
        const SemanticRisk._(
          title: 'Status rascunho',
          explanation:
              'Definição em elaboração. Pode estar '
              'incompleta ou conter erros.',
          severity: _RiskSeverity.info,
          recommendation:
              'Revise antes de usar em relatórios oficiais.',
        ),
      );
    }

    if (!hasLineage) {
      risks.add(
        const SemanticRisk._(
          title: 'Lineage parcial',
          explanation:
              'Não foi possível identificar todos os vínculos '
              'declarativos deste ativo.',
          severity: _RiskSeverity.info,
          recommendation:
              'Verifique as relações com datasets e mapeamentos.',
        ),
      );
    }

    return risks;
  }

  // -------------------------------------------------------------------------
  // Individual risk card
  // -------------------------------------------------------------------------

  Widget _buildRiskCard(
    SemanticRisk risk,
    Brightness brightness,
  ) {
    final dark = brightness == Brightness.dark;
    final severityColor = _colorFor(risk._severity, brightness);
    final surfaceBg =
        dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final mutedText =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final infoColor = dark ? DelfosColors.infoDark : DelfosColors.info;

    return Container(
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border(
          left: BorderSide(
            color: severityColor,
            width: 3,
          ),
        ),
      ),
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                _iconFor(risk._severity),
                size: DelfosIconSizes.xs,
                color: severityColor,
              ),
              const SizedBox(width: DelfosSpacing.xxs),
              Flexible(
                child: Text(
                  risk.title,
                  style: TextStyle(
                    color: severityColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xxs),
          Text(
            risk.explanation,
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (risk.recommendation != null) ...[
            const SizedBox(height: DelfosSpacing.xxs),
            Text(
              '→ ${risk.recommendation}',
              style: TextStyle(
                color: infoColor,
                fontSize: 12,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (risks.isEmpty) return const SizedBox.shrink();

    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final mutedText =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final badgeFg = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final badgeBg =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              'Riscos semânticos',
              style: TextStyle(
                color: mutedText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: DelfosSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: DelfosSpacing.xxs,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(DelfosRadius.xs),
              ),
              child: Text(
                '${risks.length}',
                style: TextStyle(
                  color: badgeFg,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.xs),
        for (int i = 0; i < risks.length; i++) ...[
          _buildRiskCard(risks[i], brightness),
          if (i < risks.length - 1) const SizedBox(height: DelfosSpacing.xs),
        ],
      ],
    );
  }
}
