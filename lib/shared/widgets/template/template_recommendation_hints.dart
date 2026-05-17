import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Tone of a deterministic template recommendation hint.
enum TemplateHintTone { positive, info, warning }

/// A single deterministic hint about template potential.
class TemplateRecommendationHint {
  const TemplateRecommendationHint({
    required this.message,
    this.tone = TemplateHintTone.info,
  });

  final String message;
  final TemplateHintTone tone;
}

/// Renders deterministic, heuristic-based hints about an asset's template
/// potential.
///
/// No AI, no model — only simple rules over declarative metadata.
class TemplateRecommendationHints extends StatelessWidget {
  const TemplateRecommendationHints({
    required this.hints,
    super.key,
  });

  final List<TemplateRecommendationHint> hints;

  // -- Static factories -----------------------------------------------------

  static List<TemplateRecommendationHint> forDashboard({
    String? description,
    required String status,
    required int widgetCount,
    required int sectionCount,
    required int filterCount,
    required List<String> tags,
  }) {
    final hints = <TemplateRecommendationHint>[];
    if (widgetCount >= 3 && filterCount > 0) {
      hints.add(
        const TemplateRecommendationHint(
          message:
              'Este dashboard tem widgets e filtros suficientes para virar '
              'template.',
          tone: TemplateHintTone.positive,
        ),
      );
    }
    if (sectionCount >= 2) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'A estrutura em seções favorece a reutilização.',
          tone: TemplateHintTone.info,
        ),
      );
    }
    if (description == null || description.isEmpty) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Adicione uma descrição antes de virar template.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (status == 'draft') {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Saia de draft para um template confiável.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (tags.isEmpty) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Defina tags para classificar o template por domínio.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    return hints;
  }

  static List<TemplateRecommendationHint> forQuery({
    String? description,
    required String status,
    required int metricCount,
    required int dimensionCount,
    required int filterCount,
    required String datasetId,
    required List<String> tags,
  }) {
    final hints = <TemplateRecommendationHint>[];
    if (metricCount == 1 && dimensionCount == 0) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Esta query parece boa candidata para um KPI.',
          tone: TemplateHintTone.info,
        ),
      );
    }
    if (metricCount >= 1 && dimensionCount == 1) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Esta estrutura parece um ranking ou comparativo.',
          tone: TemplateHintTone.info,
        ),
      );
    }
    if (metricCount >= 1 && dimensionCount >= 2) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Esta query é flexível e pronta para reutilização em '
              'dashboards.',
          tone: TemplateHintTone.positive,
        ),
      );
    }
    if (datasetId.isEmpty) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Vincule um dataset antes de virar template.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (description == null || description.isEmpty) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Este ativo precisa de descrição antes de virar template.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (status == 'draft') {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Saia de draft para um template confiável.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    return hints;
  }

  static List<TemplateRecommendationHint> forReport({
    String? description,
    required String status,
    required int sectionCount,
    required int blockCount,
    required bool hasQuery,
    required List<String> tags,
  }) {
    final hints = <TemplateRecommendationHint>[];
    if (sectionCount >= 2 && blockCount >= 2 && hasQuery) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Este relatório tem estrutura suficiente para virar '
              'template.',
          tone: TemplateHintTone.positive,
        ),
      );
    }
    if (!hasQuery) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Vincule uma query para um relatório reutilizável.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (status == 'draft') {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Este relatório ainda depende de definições em draft.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (description == null || description.isEmpty) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Adicione uma descrição antes de virar template.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    if (tags.isEmpty) {
      hints.add(
        const TemplateRecommendationHint(
          message: 'Defina tags para classificar o template por domínio.',
          tone: TemplateHintTone.warning,
        ),
      );
    }
    return hints;
  }

  // -- Tone resolution ------------------------------------------------------

  static IconData _icon(TemplateHintTone tone) => switch (tone) {
        TemplateHintTone.positive => Icons.lightbulb_outline,
        TemplateHintTone.info => Icons.tips_and_updates_outlined,
        TemplateHintTone.warning => Icons.priority_high_outlined,
      };

  static Color _foreground(TemplateHintTone tone, Brightness b) {
    final dark = b == Brightness.dark;
    return switch (tone) {
      TemplateHintTone.positive =>
        dark ? DelfosColors.successDark : DelfosColors.success,
      TemplateHintTone.info => dark ? DelfosColors.infoDark : DelfosColors.info,
      TemplateHintTone.warning =>
        dark ? DelfosColors.warningDark : DelfosColors.warning,
    };
  }

  static Color _background(TemplateHintTone tone, Brightness b) {
    final dark = b == Brightness.dark;
    return switch (tone) {
      TemplateHintTone.positive =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      TemplateHintTone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      TemplateHintTone.warning =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
    };
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    if (hints.isEmpty) {
      final muted = brightness == Brightness.dark
          ? DelfosColors.darkMutedText
          : DelfosColors.lightMutedText;
      return Text(
        'Nenhuma recomendação de template no momento.',
        style: TextStyle(
          color: muted,
          fontSize: 12,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final hint in hints)
          Padding(
            padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
            child: _HintRow(hint: hint, brightness: brightness),
          ),
      ],
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({required this.hint, required this.brightness});

  final TemplateRecommendationHint hint;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final fg = TemplateRecommendationHints._foreground(hint.tone, brightness);
    final bg = TemplateRecommendationHints._background(hint.tone, brightness);

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.xs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        border: Border(left: BorderSide(color: fg, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            TemplateRecommendationHints._icon(hint.tone),
            size: DelfosIconSizes.sm,
            color: fg,
          ),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: Text(
              hint.message,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
