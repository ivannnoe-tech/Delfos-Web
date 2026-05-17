import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Single criterion contributing to template readiness.
class TemplateReadinessCriterion {
  const TemplateReadinessCriterion({
    required this.label,
    required this.met,
    this.hint,
  });

  final String label;
  final bool met;

  /// Short guidance shown when the criterion is unmet.
  final String? hint;
}

/// Discrete readiness score derived from the ratio of met criteria.
enum TemplateReadinessLevel {
  notRecommended,
  almostReady,
  templateReady,
  templatePremium,
}

/// Visual readiness indicator answering "este ativo pode virar template?".
///
/// Pure heuristic over declarative metadata — no template engine, no
/// generation, no import/export.
class TemplateReadinessCard extends StatelessWidget {
  const TemplateReadinessCard({
    required this.criteria,
    required this.assetLabel,
    this.compact = false,
    super.key,
  });

  /// Criteria evaluated for this asset.
  final List<TemplateReadinessCriterion> criteria;

  /// Asset kind used in the generated guidance text, e.g. "dashboard".
  final String assetLabel;

  final bool compact;

  // -- Static factories -----------------------------------------------------

  static List<TemplateReadinessCriterion> forDashboard({
    required String name,
    String? description,
    required String status,
    required int widgetCount,
    required int sectionCount,
    required int filterCount,
    required List<String> tags,
  }) =>
      [
        TemplateReadinessCriterion(label: 'Nome claro', met: name.isNotEmpty),
        TemplateReadinessCriterion(
          label: 'Descrição definida',
          met: description != null && description.isNotEmpty,
          hint: 'Adicione uma descrição para orientar quem reutilizar.',
        ),
        TemplateReadinessCriterion(
          label: 'Status verificado',
          met: status == 'active' ||
              status == 'verified' ||
              status == 'certified',
          hint: 'Saia de draft antes de transformar em template.',
        ),
        TemplateReadinessCriterion(
          label: 'Não deprecado ou arquivado',
          met: status != 'deprecated' && status != 'archived',
        ),
        TemplateReadinessCriterion(
          label: 'Widgets declarados',
          met: widgetCount > 0,
          hint: 'Um dashboard reutilizável precisa de widgets.',
        ),
        TemplateReadinessCriterion(
          label: 'Seções estruturadas',
          met: sectionCount > 0,
          hint: 'Organize seções para uma estrutura reaproveitável.',
        ),
        TemplateReadinessCriterion(
          label: 'Filtros declarativos',
          met: filterCount > 0,
          hint: 'Filtros tornam o template adaptável a novos contextos.',
        ),
        TemplateReadinessCriterion(
          label: 'Tags de domínio',
          met: tags.isNotEmpty,
          hint: 'Tags ajudam a catalogar o template por domínio.',
        ),
      ];

  static List<TemplateReadinessCriterion> forQuery({
    required String name,
    String? description,
    required String status,
    required int metricCount,
    required int dimensionCount,
    required String datasetId,
    required List<String> tags,
  }) =>
      [
        TemplateReadinessCriterion(label: 'Nome claro', met: name.isNotEmpty),
        TemplateReadinessCriterion(
          label: 'Descrição definida',
          met: description != null && description.isNotEmpty,
          hint: 'Descreva a intenção da query para reutilização.',
        ),
        TemplateReadinessCriterion(
          label: 'Status verificado',
          met: status == 'active' ||
              status == 'verified' ||
              status == 'certified',
          hint: 'Saia de draft antes de transformar em template.',
        ),
        TemplateReadinessCriterion(
          label: 'Não deprecado ou arquivado',
          met: status != 'deprecated' && status != 'archived',
        ),
        TemplateReadinessCriterion(
          label: 'Dataset vinculado',
          met: datasetId.isNotEmpty,
          hint: 'Sem dataset a query não é reaproveitável.',
        ),
        TemplateReadinessCriterion(
          label: 'Métricas declaradas',
          met: metricCount > 0,
          hint: 'Declare ao menos uma métrica.',
        ),
        TemplateReadinessCriterion(
          label: 'Dimensões declaradas',
          met: dimensionCount > 0,
          hint: 'Dimensões ampliam a reutilização da query.',
        ),
        TemplateReadinessCriterion(
          label: 'Tags de domínio',
          met: tags.isNotEmpty,
          hint: 'Tags ajudam a catalogar o template por domínio.',
        ),
      ];

  static List<TemplateReadinessCriterion> forReport({
    required String name,
    String? description,
    required String status,
    required int sectionCount,
    required int blockCount,
    required bool hasQuery,
    required List<String> tags,
  }) =>
      [
        TemplateReadinessCriterion(label: 'Nome claro', met: name.isNotEmpty),
        TemplateReadinessCriterion(
          label: 'Descrição definida',
          met: description != null && description.isNotEmpty,
          hint: 'Descreva o propósito do relatório.',
        ),
        TemplateReadinessCriterion(
          label: 'Status verificado',
          met: status == 'active' ||
              status == 'verified' ||
              status == 'certified',
          hint: 'Relatórios em draft ainda dependem de definições.',
        ),
        TemplateReadinessCriterion(
          label: 'Não deprecado ou arquivado',
          met: status != 'deprecated' && status != 'archived',
        ),
        TemplateReadinessCriterion(
          label: 'Query vinculada',
          met: hasQuery,
          hint: 'Vincule uma query para um relatório reaproveitável.',
        ),
        TemplateReadinessCriterion(
          label: 'Seções estruturadas',
          met: sectionCount > 0,
          hint: 'Organize seções para reutilização.',
        ),
        TemplateReadinessCriterion(
          label: 'Blocos declarados',
          met: blockCount > 0,
          hint: 'Adicione blocos de conteúdo.',
        ),
        TemplateReadinessCriterion(
          label: 'Tags de domínio',
          met: tags.isNotEmpty,
          hint: 'Tags ajudam a catalogar o template por domínio.',
        ),
      ];

  // -- Level computation ----------------------------------------------------

  static TemplateReadinessLevel computeLevel(
    List<TemplateReadinessCriterion> criteria,
  ) {
    if (criteria.isEmpty) return TemplateReadinessLevel.notRecommended;
    final ratio = criteria.where((c) => c.met).length / criteria.length;
    if (ratio < 0.5) return TemplateReadinessLevel.notRecommended;
    if (ratio < 0.8) return TemplateReadinessLevel.almostReady;
    if (ratio < 1.0) return TemplateReadinessLevel.templateReady;
    return TemplateReadinessLevel.templatePremium;
  }

  static String _levelLabel(TemplateReadinessLevel level) => switch (level) {
        TemplateReadinessLevel.notRecommended => 'Não recomendado',
        TemplateReadinessLevel.almostReady => 'Quase pronto',
        TemplateReadinessLevel.templateReady => 'Pronto para template',
        TemplateReadinessLevel.templatePremium => 'Template premium',
      };

  static IconData _levelIcon(TemplateReadinessLevel level) => switch (level) {
        TemplateReadinessLevel.notRecommended => Icons.block_outlined,
        TemplateReadinessLevel.almostReady => Icons.pending_outlined,
        TemplateReadinessLevel.templateReady =>
          Icons.dashboard_customize_outlined,
        TemplateReadinessLevel.templatePremium => Icons.workspace_premium,
      };

  static Color _levelColor(TemplateReadinessLevel level, Brightness b) {
    final dark = b == Brightness.dark;
    return switch (level) {
      TemplateReadinessLevel.notRecommended =>
        dark ? DelfosColors.dangerDark : DelfosColors.danger,
      TemplateReadinessLevel.almostReady =>
        dark ? DelfosColors.warningDark : DelfosColors.warning,
      TemplateReadinessLevel.templateReady =>
        dark ? DelfosColors.infoDark : DelfosColors.info,
      TemplateReadinessLevel.templatePremium =>
        dark ? DelfosColors.purpleDark : DelfosColors.purple,
    };
  }

  static Color _levelSurface(TemplateReadinessLevel level, Brightness b) {
    final dark = b == Brightness.dark;
    return switch (level) {
      TemplateReadinessLevel.notRecommended =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      TemplateReadinessLevel.almostReady =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      TemplateReadinessLevel.templateReady =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      TemplateReadinessLevel.templatePremium =>
        dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface,
    };
  }

  String _guidanceText(TemplateReadinessLevel level) {
    final pending = criteria.where((c) => !c.met).toList();
    switch (level) {
      case TemplateReadinessLevel.templatePremium:
        return 'Este $assetLabel está pronto para virar um template premium '
            'reutilizável.';
      case TemplateReadinessLevel.templateReady:
        return 'Este $assetLabel está pronto para reutilização como template.';
      case TemplateReadinessLevel.almostReady:
        final first =
            pending.isNotEmpty ? pending.first.label.toLowerCase() : '';
        return 'Este $assetLabel está quase pronto — falta definir $first.';
      case TemplateReadinessLevel.notRecommended:
        return 'Este $assetLabel ainda não é recomendado como template; '
            'complete os critérios pendentes.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final level = computeLevel(criteria);
    final metCount = criteria.where((c) => c.met).length;
    final ratio = criteria.isEmpty ? 0.0 : metCount / criteria.length;
    final levelColor = _levelColor(level, brightness);
    final surfaceColor =
        dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final borderColor =
        dark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final checkColor = dark ? DelfosColors.successDark : DelfosColors.success;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                _levelIcon(level),
                size: DelfosIconSizes.md,
                color: levelColor,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  'Prontidão para template',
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
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: _levelSurface(level, brightness),
                  borderRadius: BorderRadius.circular(DelfosRadius.sm),
                ),
                child: Text(
                  _levelLabel(level),
                  style: TextStyle(
                    color: levelColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(DelfosRadius.xs),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: dark
                    ? DelfosColors.darkSurfaceMuted
                    : DelfosColors.lightSurfaceMuted,
                valueColor: AlwaysStoppedAnimation<Color>(levelColor),
              ),
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Text(
            _guidanceText(level),
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: DelfosSpacing.sm),
            for (final c in criteria)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.xxs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          c.met ? Icons.check : Icons.close,
                          size: DelfosIconSizes.xs,
                          color: c.met ? checkColor : mutedColor,
                        ),
                        const SizedBox(width: DelfosSpacing.xs),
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
                    if (!c.met && c.hint != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: DelfosIconSizes.xs + DelfosSpacing.xs,
                        ),
                        child: Text(
                          c.hint!,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            '$metCount de ${criteria.length} critérios atendidos.',
            style: TextStyle(color: mutedColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
