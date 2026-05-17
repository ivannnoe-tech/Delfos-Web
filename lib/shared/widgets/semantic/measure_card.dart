import 'package:flutter/material.dart';

import 'package:delfos_web/core/theme/tokens.dart';
import 'package:delfos_web/shared/widgets/semantic/governance_status_badge.dart';
import 'package:delfos_web/shared/widgets/semantic/semantic_type_badge.dart';

/// Card declarativo para exibir uma medida/metrica com informacoes de
/// agregacao, governanca e origem.
class MeasureCard extends StatelessWidget {
  const MeasureCard({
    required this.name,
    required this.fieldKey,
    this.aggregation,
    this.semanticType,
    this.datasetName,
    this.status,
    this.description,
    this.onTap,
    super.key,
  });

  final String name;
  final String fieldKey;
  final String? aggregation;
  final String? semanticType;
  final String? datasetName;
  final String? status;
  final String? description;
  final VoidCallback? onTap;

  // ---------------------------------------------------------------------------
  // Aggregation mapping
  // ---------------------------------------------------------------------------

  static const _aggregationMap = <String, _AggregationEntry>{
    'sum': _AggregationEntry(Icons.functions, 'Soma', _Tone.success),
    'avg': _AggregationEntry(Icons.calculate, 'Media', _Tone.info),
    'count': _AggregationEntry(Icons.tag, 'Contagem', _Tone.info),
    'min': _AggregationEntry(Icons.arrow_downward, 'Minimo', _Tone.info),
    'max': _AggregationEntry(Icons.arrow_upward, 'Maximo', _Tone.info),
    'calculated':
        _AggregationEntry(Icons.auto_awesome, 'Calculada', _Tone.purple),
  };

  static const _aggregationFallback =
      _AggregationEntry(Icons.help_outline, 'Nao definida', _Tone.neutral);

  // ---------------------------------------------------------------------------
  // Color resolution
  // ---------------------------------------------------------------------------

  static Color _toneFg(_Tone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      _Tone.success => dark ? DelfosColors.successDark : DelfosColors.success,
      _Tone.info => dark ? DelfosColors.infoDark : DelfosColors.info,
      _Tone.purple => dark ? DelfosColors.purpleDark : DelfosColors.purple,
      _Tone.neutral =>
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _toneBg(_Tone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      _Tone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      _Tone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      _Tone.purple =>
        dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface,
      _Tone.neutral =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final surfaceColor =
        isDark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final borderColor =
        isDark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor =
        isDark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = isDark ? DelfosColors.darkText : DelfosColors.lightText;
    final primaryColor =
        isDark ? DelfosColors.primaryDark : DelfosColors.primary;

    final content = Padding(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1 — header
          Row(
            children: [
              Icon(Icons.show_chart,
                  color: primaryColor, size: DelfosIconSizes.md,),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (aggregation != null) ...[
                const SizedBox(width: DelfosSpacing.xs),
                _buildAggregationBadge(brightness),
              ],
            ],
          ),
          const SizedBox(height: DelfosSpacing.xxs),

          // Row 2 — fieldKey
          Opacity(
            opacity: DelfosOpacity.subtle,
            child: Text(
              fieldKey,
              style: TextStyle(
                  fontSize: 11, fontFamily: 'monospace', color: mutedColor,),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Row 3 — description (conditional)
          if (description != null) ...[
            const SizedBox(height: DelfosSpacing.xxs),
            Text(
              description!,
              style: TextStyle(fontSize: 12, color: mutedColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          // Row 4 — footer chips
          if (semanticType != null ||
              datasetName != null ||
              status != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Wrap(
              spacing: DelfosSpacing.xxs,
              runSpacing: DelfosSpacing.xxs,
              children: [
                if (semanticType != null)
                  SemanticTypeBadge(
                      semanticType: semanticType!, compact: true,),
                if (datasetName != null) _buildDatasetChip(brightness),
                if (status != null)
                  GovernanceStatusBadge(status: status!, compact: true),
              ],
            ),
          ],
        ],
      ),
    );

    final container = Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        border: Border.all(color: borderColor),
      ),
      child: content,
    );

    if (onTap == null) return container;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(DelfosRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        child: container,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Private builder helpers
  // ---------------------------------------------------------------------------

  Widget _buildAggregationBadge(Brightness brightness) {
    final key = aggregation?.toLowerCase();
    final entry = _aggregationMap[key ?? ''] ?? _aggregationFallback;
    final fg = _toneFg(entry.tone, brightness);
    final bg = _toneBg(entry.tone, brightness);

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: DelfosSpacing.xs, vertical: 4,),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(entry.icon, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Text(entry.label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: fg,),),
        ],
      ),
    );
  }

  Widget _buildDatasetChip(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final fg =
        isDark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final bg =
        isDark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: DelfosSpacing.xs, vertical: 4,),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storage, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Text(datasetName!,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: fg,),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Private helpers
// -----------------------------------------------------------------------------

enum _Tone { success, info, purple, neutral }

class _AggregationEntry {
  const _AggregationEntry(this.icon, this.label, this.tone);
  final IconData icon;
  final String label;
  final _Tone tone;
}
