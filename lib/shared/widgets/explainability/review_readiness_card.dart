import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

class ReadinessCriterion {
  const ReadinessCriterion({
    required this.label,
    required this.met,
    this.action,
  });

  final String label;
  final bool met;
  final String? action;
}

enum ReadinessLevel { notReady, needsWork, almostReady, ready }

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// Review readiness checklist — shows what's needed before an asset is
/// "ready for review".
class ReviewReadinessCard extends StatelessWidget {
  const ReviewReadinessCard({
    required this.criteria,
    this.compact = false,
    super.key,
  });

  final List<ReadinessCriterion> criteria;
  final bool compact;

  // -- Static factories -----------------------------------------------------

  static List<ReadinessCriterion> forDataset({
    String? description,
    required String status,
    required int fieldCount,
    required List<String> tags,
    String? connectionId,
  }) => [
    ReadinessCriterion(label: 'Descrição preenchida', met: description != null && description.isNotEmpty, action: 'Adicione uma descrição'),
    ReadinessCriterion(label: 'Status definido', met: status != 'draft', action: 'Altere o status de draft'),
    ReadinessCriterion(label: 'Campos declarados', met: fieldCount > 0, action: 'Declare campos no dataset'),
    ReadinessCriterion(label: 'Tags definidas', met: tags.isNotEmpty, action: 'Adicione tags para categorização'),
    ReadinessCriterion(label: 'Conexão configurada', met: connectionId != null, action: 'Configure uma conexão'),
  ];

  static List<ReadinessCriterion> forQuery({
    String? description,
    required String status,
    required int metricCount,
    required int dimensionCount,
    required String datasetId,
    required List<String> tags,
  }) => [
    ReadinessCriterion(label: 'Descrição preenchida', met: description != null && description.isNotEmpty, action: 'Adicione uma descrição'),
    ReadinessCriterion(label: 'Status definido', met: status != 'draft', action: 'Altere o status de draft'),
    ReadinessCriterion(label: 'Métricas declaradas', met: metricCount > 0, action: 'Adicione métricas'),
    ReadinessCriterion(label: 'Dimensões declaradas', met: dimensionCount > 0, action: 'Adicione dimensões'),
    ReadinessCriterion(label: 'Dataset vinculado', met: datasetId.isNotEmpty, action: 'Vincule um dataset'),
    ReadinessCriterion(label: 'Tags definidas', met: tags.isNotEmpty, action: 'Adicione tags'),
  ];

  // -- Readiness computation ------------------------------------------------

  static ReadinessLevel computeLevel(List<ReadinessCriterion> criteria) {
    if (criteria.isEmpty) return ReadinessLevel.ready;
    final ratio = criteria.where((c) => c.met).length / criteria.length;
    if (ratio <= 0.25) return ReadinessLevel.notReady;
    if (ratio <= 0.50) return ReadinessLevel.needsWork;
    if (ratio <= 0.75) return ReadinessLevel.almostReady;
    return ReadinessLevel.ready;
  }

  // -- Level mapping --------------------------------------------------------

  static String _levelLabel(ReadinessLevel level) => switch (level) {
    ReadinessLevel.notReady => 'Não pronto',
    ReadinessLevel.needsWork => 'Precisa ajustes',
    ReadinessLevel.almostReady => 'Quase pronto',
    ReadinessLevel.ready => 'Pronto para revisão',
  };

  static IconData _levelIcon(ReadinessLevel level) => switch (level) {
    ReadinessLevel.notReady => Icons.cancel_outlined,
    ReadinessLevel.needsWork => Icons.build_circle_outlined,
    ReadinessLevel.almostReady => Icons.pending_outlined,
    ReadinessLevel.ready => Icons.check_circle_outlined,
  };

  static Color _levelColor(ReadinessLevel level, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (level) {
      ReadinessLevel.notReady => dark ? DelfosColors.dangerDark : DelfosColors.danger,
      ReadinessLevel.needsWork => dark ? DelfosColors.warningDark : DelfosColors.warning,
      ReadinessLevel.almostReady => dark ? DelfosColors.infoDark : DelfosColors.info,
      ReadinessLevel.ready => dark ? DelfosColors.successDark : DelfosColors.success,
    };
  }

  static Color _levelSurface(ReadinessLevel level, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (level) {
      ReadinessLevel.notReady => dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      ReadinessLevel.needsWork => dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      ReadinessLevel.almostReady => dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      ReadinessLevel.ready => dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
    };
  }

  // -- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final level = computeLevel(criteria);
    final metCount = criteria.where((c) => c.met).length;
    final levelColor = _levelColor(level, brightness);
    final surfaceColor = dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final borderColor = dark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor = dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final ratio = criteria.isEmpty ? 1.0 : metCount / criteria.length;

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
          // Header
          Row(
            children: [
              Icon(_levelIcon(level), size: DelfosIconSizes.md, color: levelColor),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  'Prontidão para revisão',
                  style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.xs, vertical: 2),
                decoration: BoxDecoration(
                  color: _levelSurface(level, brightness),
                  borderRadius: BorderRadius.circular(DelfosRadius.sm),
                ),
                child: Text(
                  _levelLabel(level),
                  style: TextStyle(color: levelColor, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(DelfosRadius.xs),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
                valueColor: AlwaysStoppedAnimation<Color>(levelColor),
              ),
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          // Checklist rows (only when not compact)
          if (!compact)
            ...criteria.map((c) => _buildCriterionRow(c, brightness, mutedColor, textColor)),
          const SizedBox(height: DelfosSpacing.xs),
          // Summary text
          Text(
            '$metCount de ${criteria.length} critérios atendidos.',
            style: TextStyle(color: mutedColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCriterionRow(
    ReadinessCriterion criterion,
    Brightness brightness,
    Color mutedColor,
    Color textColor,
  ) {
    final dark = brightness == Brightness.dark;
    final checkColor = dark ? DelfosColors.successDark : DelfosColors.success;
    final crossColor = dark ? DelfosColors.dangerDark : DelfosColors.danger;

    return Padding(
      padding: const EdgeInsets.only(bottom: DelfosSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                criterion.met ? Icons.check : Icons.close,
                size: DelfosIconSizes.xs,
                color: criterion.met ? checkColor : crossColor,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  criterion.label,
                  style: TextStyle(color: criterion.met ? textColor : mutedColor, fontSize: 12),
                ),
              ),
            ],
          ),
          if (!criterion.met && criterion.action != null)
            Padding(
              padding: const EdgeInsets.only(left: DelfosIconSizes.xs + DelfosSpacing.xs),
              child: Text(
                criterion.action!,
                style: TextStyle(color: mutedColor, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ),
    );
  }
}
