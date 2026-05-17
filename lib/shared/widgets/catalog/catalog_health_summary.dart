import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

class CatalogHealthData {
  const CatalogHealthData({
    required this.totalAssets,
    required this.activeCount,
    required this.draftCount,
    required this.archivedCount,
    required this.withDescription,
    required this.withTags,
    required this.warningCount,
    required this.typeBreakdown,
  });

  final int totalAssets;
  final int activeCount;
  final int draftCount;
  final int archivedCount;
  final int withDescription;
  final int withTags;
  final int warningCount;
  final List<CatalogTypeCount> typeBreakdown;
}

class CatalogTypeCount {
  const CatalogTypeCount({
    required this.label,
    required this.icon,
    required this.count,
    required this.activeCount,
    required this.route,
  });

  final String label;
  final IconData icon;
  final int count;
  final int activeCount;
  final String route;
}

/// Aggregate health overview for all catalog analytics assets.
class CatalogHealthSummary extends StatelessWidget {
  const CatalogHealthSummary({
    required this.data,
    this.onNavigate,
    super.key,
  });

  final CatalogHealthData data;
  final void Function(String route)? onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, colors),
          const SizedBox(height: DelfosSpacing.md),
          _buildStatusBar(context),
          const SizedBox(height: DelfosSpacing.md),
          _buildMetrics(context),
          if (data.typeBreakdown.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.md),
            _buildTypeBreakdown(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colors) {
    return Row(
      children: [
        Icon(Icons.health_and_safety, color: colors.primary, size: DelfosIconSizes.lg),
        const SizedBox(width: DelfosSpacing.xs),
        Text(
          'Saúde do Catálogo',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
        ),
        const Spacer(),
        Container(
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.xs),
          decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            '${data.totalAssets}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: DelfosTypography.labelWeight,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBar(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final total = data.totalAssets;
    final success = dark ? DelfosColors.successDark : DelfosColors.success;
    final warning = dark ? DelfosColors.warningDark : DelfosColors.warning;
    final muted = dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
          child: SizedBox(
            height: 8,
            width: double.infinity,
            child: total == 0
                ? Container(color: muted.withValues(alpha: 0.3))
                : Row(children: [
                    if (data.activeCount > 0)
                      Flexible(flex: data.activeCount, child: Container(color: success)),
                    if (data.draftCount > 0)
                      Flexible(flex: data.draftCount, child: Container(color: warning)),
                    if (data.archivedCount > 0)
                      Flexible(flex: data.archivedCount, child: Container(color: muted)),
                  ],),
          ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Row(children: [
          _legendDot(context, success, 'Ativos ${data.activeCount}'),
          const SizedBox(width: DelfosSpacing.md),
          _legendDot(context, warning, 'Rascunhos ${data.draftCount}'),
          const SizedBox(width: DelfosSpacing.md),
          _legendDot(context, muted, 'Arquivados ${data.archivedCount}'),
        ],),
      ],
    );
  }

  Widget _legendDot(BuildContext context, Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: DelfosSpacing.xxs),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],);
  }

  Widget _buildMetrics(BuildContext context) {
    final total = data.totalAssets;
    final descPct = total > 0 ? (data.withDescription / total) * 100 : 0.0;
    final tagsPct = total > 0 ? (data.withTags / total) * 100 : 0.0;

    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      children: [
        _MetricChip(icon: Icons.description, label: '${data.withDescription}/$total com descrição', tone: _pctTone(descPct)),
        _MetricChip(icon: Icons.label, label: '${data.withTags}/$total com tags', tone: _pctTone(tagsPct)),
        _MetricChip(icon: Icons.warning_amber, label: '${data.warningCount} avisos', tone: data.warningCount > 0 ? _ChipTone.danger : _ChipTone.success),
      ],
    );
  }

  static _ChipTone _pctTone(double pct) {
    if (pct >= 70) return _ChipTone.success;
    if (pct >= 40) return _ChipTone.warning;
    return _ChipTone.danger;
  }

  Widget _buildTypeBreakdown() {
    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      children: [
        for (final type in data.typeBreakdown)
          _TypeCard(type: type, onNavigate: onNavigate),
      ],
    );
  }
}

enum _ChipTone { success, warning, danger }

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.label, required this.tone});

  final IconData icon;
  final String label;
  final _ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = _fg(dark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.sm, vertical: DelfosSpacing.xxs),
      decoration: BoxDecoration(color: _bg(dark), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: DelfosIconSizes.sm, color: fg),
        const SizedBox(width: DelfosSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: fg,
            fontWeight: DelfosTypography.labelWeight,
          ),
        ),
      ],),
    );
  }

  Color _fg(bool dark) => switch (tone) {
    _ChipTone.success => dark ? DelfosColors.successDark : DelfosColors.success,
    _ChipTone.warning => dark ? DelfosColors.warningDark : DelfosColors.warning,
    _ChipTone.danger => dark ? DelfosColors.dangerDark : DelfosColors.danger,
  };

  Color _bg(bool dark) => switch (tone) {
    _ChipTone.success => dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
    _ChipTone.warning => dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
    _ChipTone.danger => dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
  };
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.type, this.onNavigate});

  final CatalogTypeCount type;
  final void Function(String route)? onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final card = Container(
      constraints: const BoxConstraints(minWidth: 200),
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(type.icon, size: DelfosIconSizes.md, color: colors.primary),
        const SizedBox(width: DelfosSpacing.xs),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              type.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: DelfosTypography.labelWeight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${type.count} total · ${type.activeCount} ativos',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (onNavigate != null) ...[
          const SizedBox(width: DelfosSpacing.xs),
          Icon(Icons.arrow_forward_ios, size: DelfosIconSizes.xs, color: colors.onSurfaceVariant),
        ],
      ],),
    );
    if (onNavigate == null) return card;
    return InkWell(
      onTap: () => onNavigate!(type.route),
      borderRadius: BorderRadius.circular(DelfosRadius.md),
      child: card,
    );
  }
}
