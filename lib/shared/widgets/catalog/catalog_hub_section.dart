import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_models.dart';

/// Section card used in the Catalog Hub to represent one asset type
/// (datasets, queries, dashboards, etc.). Displays counts, status chips,
/// quality indicators, and optional action buttons.
class CatalogHubSection extends StatefulWidget {
  const CatalogHubSection({
    required this.title,
    required this.icon,
    required this.tone,
    required this.totalCount,
    required this.activeCount,
    required this.draftCount,
    this.description,
    this.qualityLabel,
    this.qualityTone,
    this.warningCount = 0,
    this.withDescriptionCount = 0,
    this.onViewAll,
    this.onCreateNew,
    super.key,
  });

  final String title;
  final IconData icon;
  final CatalogBadgeTone tone;
  final int totalCount;
  final int activeCount;
  final int draftCount;
  final String? description;
  final String? qualityLabel;
  final CatalogBadgeTone? qualityTone;
  final int warningCount;
  final int withDescriptionCount;
  final VoidCallback? onViewAll;
  final VoidCallback? onCreateNew;

  @override
  State<CatalogHubSection> createState() => _CatalogHubSectionState();
}

class _CatalogHubSectionState extends State<CatalogHubSection> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;

    final card = AnimatedContainer(
      duration: DelfosDurations.fast,
      curve: DelfosCurves.defaultCurve,
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
        boxShadow: _hovered ? DelfosShadows.card : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, colors, isDark),
          if (_hasStatusChips) ...[
            const SizedBox(height: DelfosSpacing.sm),
            _buildStatusChips(context, colors, isDark),
          ],
          if (_hasQualityRow) ...[
            const SizedBox(height: DelfosSpacing.xs),
            _buildQualityRow(context, colors, isDark),
          ],
          if (_hasActions) ...[
            const SizedBox(height: DelfosSpacing.sm),
            _buildActions(context, colors),
          ],
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: widget.onViewAll != null
          ? InkWell(
              onTap: widget.onViewAll,
              borderRadius: BorderRadius.circular(DelfosRadius.lg),
              child: card,
            )
          : card,
    );
  }

  bool get _hasStatusChips =>
      widget.activeCount > 0 ||
      widget.draftCount > 0 ||
      (widget.totalCount - widget.activeCount - widget.draftCount) > 0;

  bool get _hasQualityRow =>
      widget.qualityLabel != null ||
      widget.warningCount > 0 ||
      widget.withDescriptionCount > 0;

  bool get _hasActions =>
      widget.onViewAll != null || widget.onCreateNew != null;

  // -- Header -----------------------------------------------------------------

  Widget _buildHeader(
    BuildContext context,
    ColorScheme colors,
    bool isDark,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _toneSurface(colors, isDark, widget.tone),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            size: DelfosIconSizes.md,
            color: _toneColor(colors, isDark, widget.tone),
          ),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
              ),
              if (widget.description != null) ...[
                const SizedBox(height: 2),
                Text(
                  widget.description!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: DelfosSpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.xs,
            vertical: DelfosSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: _toneSurface(colors, isDark, widget.tone),
            borderRadius: BorderRadius.circular(DelfosRadius.sm),
          ),
          child: Text(
            '${widget.totalCount}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _toneColor(colors, isDark, widget.tone),
                ),
          ),
        ),
      ],
    );
  }

  // -- Status chips -----------------------------------------------------------

  Widget _buildStatusChips(
    BuildContext context,
    ColorScheme colors,
    bool isDark,
  ) {
    final remaining =
        widget.totalCount - widget.activeCount - widget.draftCount;

    return Wrap(
      spacing: DelfosSpacing.xxs,
      runSpacing: DelfosSpacing.xxs,
      children: [
        if (widget.activeCount > 0)
          _buildChip(
            context,
            colors: colors,
            isDark: isDark,
            label: '● ${widget.activeCount} ativos',
            tone: CatalogBadgeTone.success,
          ),
        if (widget.draftCount > 0)
          _buildChip(
            context,
            colors: colors,
            isDark: isDark,
            label: '● ${widget.draftCount} rascunhos',
            tone: CatalogBadgeTone.warning,
          ),
        if (remaining > 0)
          _buildChip(
            context,
            colors: colors,
            isDark: isDark,
            label: '● $remaining outros',
            tone: CatalogBadgeTone.neutral,
          ),
      ],
    );
  }

  // -- Quality / governance row -----------------------------------------------

  Widget _buildQualityRow(
    BuildContext context,
    ColorScheme colors,
    bool isDark,
  ) {
    return Wrap(
      spacing: DelfosSpacing.xxs,
      runSpacing: DelfosSpacing.xxs,
      children: [
        if (widget.qualityLabel != null)
          _buildChip(
            context,
            colors: colors,
            isDark: isDark,
            label: widget.qualityLabel!,
            tone: widget.qualityTone ?? CatalogBadgeTone.neutral,
          ),
        if (widget.warningCount > 0)
          _buildChip(
            context,
            colors: colors,
            isDark: isDark,
            label: '${widget.warningCount} avisos',
            tone: CatalogBadgeTone.danger,
            icon: Icons.warning_amber,
          ),
        if (widget.withDescriptionCount > 0)
          _buildChip(
            context,
            colors: colors,
            isDark: isDark,
            label: '${widget.withDescriptionCount} com descrição',
            tone: CatalogBadgeTone.info,
          ),
      ],
    );
  }

  // -- Actions ----------------------------------------------------------------

  Widget _buildActions(BuildContext context, ColorScheme colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (widget.onViewAll != null)
          TextButton(
            onPressed: widget.onViewAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: DelfosSpacing.xs,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              foregroundColor: colors.primary,
            ),
            child: const Text('Ver todos →'),
          ),
        if (widget.onCreateNew != null) ...[
          if (widget.onViewAll != null)
            const SizedBox(width: DelfosSpacing.xs),
          TextButton(
            onPressed: widget.onCreateNew,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: DelfosSpacing.xs,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              foregroundColor: colors.onSurfaceVariant,
            ),
            child: const Text('+ Novo'),
          ),
        ],
      ],
    );
  }

  // -- Chip helper ------------------------------------------------------------

  Widget _buildChip(
    BuildContext context, {
    required ColorScheme colors,
    required bool isDark,
    required String label,
    required CatalogBadgeTone tone,
    IconData? icon,
  }) {
    final fg = _toneColor(colors, isDark, tone);
    final bg = _toneSurface(colors, isDark, tone);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.xs,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: DelfosSpacing.xxs),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // -- Tone helpers -----------------------------------------------------------

  static Color _toneColor(
    ColorScheme colors,
    bool isDark,
    CatalogBadgeTone tone,
  ) {
    return switch (tone) {
      CatalogBadgeTone.primary => colors.primary,
      CatalogBadgeTone.success =>
        isDark ? DelfosColors.successDark : DelfosColors.success,
      CatalogBadgeTone.warning =>
        isDark ? DelfosColors.warningDark : DelfosColors.warning,
      CatalogBadgeTone.danger => colors.error,
      CatalogBadgeTone.info => colors.tertiary,
      CatalogBadgeTone.neutral => colors.onSurfaceVariant,
    };
  }

  static Color _toneSurface(
    ColorScheme colors,
    bool isDark,
    CatalogBadgeTone tone,
  ) {
    return switch (tone) {
      CatalogBadgeTone.primary =>
        isDark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      CatalogBadgeTone.success =>
        isDark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      CatalogBadgeTone.warning =>
        isDark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      CatalogBadgeTone.danger =>
        isDark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      CatalogBadgeTone.info =>
        isDark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      CatalogBadgeTone.neutral =>
        isDark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }
}
