import 'package:flutter/material.dart';

import 'package:delfos_web/core/theme/tokens.dart';
import 'package:delfos_web/shared/widgets/semantic/governance_status_badge.dart';
import 'package:delfos_web/shared/widgets/semantic/semantic_type_badge.dart';

/// Card declarativo para exibir uma dimensao com grupo de dominio,
/// cardinalidade e informacoes de governanca.
class DimensionCard extends StatelessWidget {
  const DimensionCard({
    required this.name,
    required this.fieldKey,
    this.domainGroup,
    this.cardinality,
    this.semanticType,
    this.datasetName,
    this.status,
    this.description,
    this.onTap,
    super.key,
  });

  final String name;
  final String fieldKey;
  final String? domainGroup;
  final String? cardinality;
  final String? semanticType;
  final String? datasetName;
  final String? status;
  final String? description;
  final VoidCallback? onTap;

  // ---------------------------------------------------------------------------
  // Domain group mapping
  // ---------------------------------------------------------------------------

  static const _domainMap = <String, _DomainEntry>{
    'tempo': _DomainEntry(Icons.calendar_month, 'Tempo', _Tone.primary),
    'geografia': _DomainEntry(Icons.public, 'Geografia', _Tone.info),
    'cliente': _DomainEntry(Icons.people, 'Cliente', _Tone.purple),
    'produto': _DomainEntry(Icons.inventory_2, 'Produto', _Tone.info),
    'financeiro':
        _DomainEntry(Icons.account_balance, 'Financeiro', _Tone.success),
    'operacional':
        _DomainEntry(Icons.settings, 'Operacional', _Tone.warning),
    'sistema': _DomainEntry(Icons.computer, 'Sistema', _Tone.neutral),
  };

  static const _domainFallback =
      _DomainEntry(Icons.category, 'Geral', _Tone.neutral);

  // ---------------------------------------------------------------------------
  // Cardinality mapping
  // ---------------------------------------------------------------------------

  static const _cardinalityMap = <String, _CardinalityEntry>{
    'low': _CardinalityEntry('Baixa', _Tone.success),
    'medium': _CardinalityEntry('Media', _Tone.info),
    'high': _CardinalityEntry('Alta', _Tone.warning),
    'unknown': _CardinalityEntry('Desconhecida', _Tone.neutral),
  };

  static const _cardinalityFallback =
      _CardinalityEntry('Desconhecida', _Tone.neutral);

  // ---------------------------------------------------------------------------
  // Color resolution
  // ---------------------------------------------------------------------------

  static Color _toneFg(_Tone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      _Tone.primary => dark ? DelfosColors.primaryDark : DelfosColors.primary,
      _Tone.success => dark ? DelfosColors.successDark : DelfosColors.success,
      _Tone.info => dark ? DelfosColors.infoDark : DelfosColors.info,
      _Tone.warning => dark ? DelfosColors.warningDark : DelfosColors.warning,
      _Tone.purple => dark ? DelfosColors.purpleDark : DelfosColors.purple,
      _Tone.neutral =>
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _toneBg(_Tone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      _Tone.primary =>
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      _Tone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      _Tone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      _Tone.warning =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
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

    final domain =
        _domainMap[domainGroup?.toLowerCase()] ?? _domainFallback;
    final domainFg = _toneFg(domain.tone, brightness);

    final content = Padding(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1 -- header
          Row(
            children: [
              Icon(domain.icon, color: domainFg, size: DelfosIconSizes.md),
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
              if (cardinality != null) ...[
                const SizedBox(width: DelfosSpacing.xs),
                _buildCardinalityBadge(brightness),
              ],
            ],
          ),
          const SizedBox(height: DelfosSpacing.xxs),

          // Row 2 -- fieldKey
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

          // Row 3 -- description (conditional)
          if (description != null) ...[
            const SizedBox(height: DelfosSpacing.xxs),
            Text(
              description!,
              style: TextStyle(fontSize: 12, color: mutedColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          // Row 4 -- footer chips
          const SizedBox(height: DelfosSpacing.xs),
          Wrap(
            spacing: DelfosSpacing.xxs,
            runSpacing: DelfosSpacing.xxs,
            children: [
              _buildTonalChip(
                  domain.icon, domain.label, domain.tone, brightness,),
              if (semanticType != null)
                SemanticTypeBadge(
                    semanticType: semanticType!, compact: true,),
              if (status != null)
                GovernanceStatusBadge(status: status!, compact: true),
              if (datasetName != null) _buildTonalChip(
                  Icons.storage, datasetName!, _Tone.neutral, brightness,),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),

          // Row 5 -- usage hint
          Text(
            domainGroup?.toLowerCase() == 'tempo'
                ? 'Recomendado para filtros temporais e agrupamento'
                : 'Disponivel para filtros e agrupamento',
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: mutedColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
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

  Widget _buildCardinalityBadge(Brightness brightness) {
    final key = cardinality?.toLowerCase();
    final entry = _cardinalityMap[key ?? ''] ?? _cardinalityFallback;
    final fg = _toneFg(entry.tone, brightness);
    final bg = _toneBg(entry.tone, brightness);

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: DelfosSpacing.xs, vertical: 4,),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Text('Card: ${entry.label}',
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: fg,),),
    );
  }

  Widget _buildTonalChip(
      IconData icon, String label, _Tone tone, Brightness brightness,) {
    final fg = _toneFg(tone, brightness);
    final bg = _toneBg(tone, brightness);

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
          Icon(icon, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Text(label,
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

enum _Tone { primary, success, info, warning, purple, neutral }

class _DomainEntry {
  const _DomainEntry(this.icon, this.label, this.tone);
  final IconData icon;
  final String label;
  final _Tone tone;
}

class _CardinalityEntry {
  const _CardinalityEntry(this.label, this.tone);
  final String label;
  final _Tone tone;
}