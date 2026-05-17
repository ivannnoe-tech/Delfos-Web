// ignore_for_file: library_private_types_in_public_api
import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

enum _RelTone { neutral, primary, success, warning, danger, info }

class AssetRelationship {
  const AssetRelationship({
    required this.label,
    required this.icon,
    this.count,
    this.targetRoute,
    this.tone = _RelTone.neutral,
  });

  final String label;
  final IconData icon;
  final int? count;
  final String? targetRoute;
  final _RelTone tone;
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// Displays "Depende de" / "Usado em" relationship chips for any asset,
/// making upstream dependencies and downstream consumers visible at a glance.
class AssetRelationshipChips extends StatelessWidget {
  const AssetRelationshipChips({
    required this.dependsOn,
    required this.usedBy,
    this.onNavigate,
    this.compact = false,
    super.key,
  });

  final List<AssetRelationship> dependsOn;
  final List<AssetRelationship> usedBy;
  final void Function(String route)? onNavigate;
  final bool compact;

  // -------------------------------------------------------------------------
  // Static factories
  // -------------------------------------------------------------------------

  static AssetRelationship datasetDep(String? datasetId) => AssetRelationship(
        label: datasetId != null ? 'Dataset vinculado' : 'Sem dataset',
        icon: Icons.storage,
        tone: datasetId != null ? _RelTone.success : _RelTone.warning,
      );

  static AssetRelationship connectionDep(String? connectionId) =>
      AssetRelationship(
        label:
            connectionId != null ? 'Conexão configurada' : 'Sem conexão',
        icon: Icons.cable,
        tone: connectionId != null ? _RelTone.info : _RelTone.neutral,
      );

  static AssetRelationship fieldMappingUsage(int count) => AssetRelationship(
        label: count > 0 ? '$count mapeamentos' : 'Sem mapeamentos',
        icon: Icons.swap_horiz,
        count: count > 0 ? count : null,
        tone: count > 0 ? _RelTone.info : _RelTone.neutral,
      );

  static AssetRelationship queryUsage(int count) => AssetRelationship(
        label: count > 0 ? '$count consultas' : 'Sem consultas',
        icon: Icons.query_stats,
        count: count > 0 ? count : null,
        tone: count > 0 ? _RelTone.primary : _RelTone.neutral,
      );

  static AssetRelationship dashboardUsage(int count) => AssetRelationship(
        label: count > 0 ? '$count dashboards' : 'Sem dashboards',
        icon: Icons.dashboard,
        count: count > 0 ? count : null,
        tone: count > 0 ? _RelTone.success : _RelTone.neutral,
      );

  static AssetRelationship reportUsage(int count) => AssetRelationship(
        label: count > 0 ? '$count relatórios' : 'Sem relatórios',
        icon: Icons.description,
        count: count > 0 ? count : null,
        tone: count > 0 ? _RelTone.info : _RelTone.neutral,
      );

  // -------------------------------------------------------------------------
  // Color resolution — mirrors SemanticQualityIndicator pattern
  // -------------------------------------------------------------------------

  static Color _foreground(_RelTone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      _RelTone.primary => dark ? DelfosColors.primaryDark : DelfosColors.primary,
      _RelTone.success => dark ? DelfosColors.successDark : DelfosColors.success,
      _RelTone.warning => dark ? DelfosColors.warningDark : DelfosColors.warning,
      _RelTone.danger => dark ? DelfosColors.dangerDark : DelfosColors.danger,
      _RelTone.info => dark ? DelfosColors.infoDark : DelfosColors.info,
      _RelTone.neutral =>
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _background(_RelTone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      _RelTone.primary =>
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      _RelTone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      _RelTone.warning =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      _RelTone.danger =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      _RelTone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      _RelTone.neutral =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }

  // -------------------------------------------------------------------------
  // Chip builder
  // -------------------------------------------------------------------------

  Widget _buildChip(AssetRelationship rel, Brightness brightness) {
    final fg = _foreground(rel.tone, brightness);
    final bg = _background(rel.tone, brightness);

    final chip = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(rel.icon, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Text(
            rel.label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (rel.count != null) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: fg.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(DelfosRadius.xs),
              ),
              child: Text(
                '${rel.count}',
                style: TextStyle(
                  color: fg,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (rel.targetRoute != null && onNavigate != null) {
      return InkWell(
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        onTap: () => onNavigate!(rel.targetRoute!),
        child: chip,
      );
    }

    return chip;
  }

  // -------------------------------------------------------------------------
  // Section builder
  // -------------------------------------------------------------------------

  Widget _buildSection({
    required String title,
    required List<AssetRelationship> items,
    required Brightness brightness,
  }) {
    final dark = brightness == Brightness.dark;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            color: mutedColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            for (final rel in items) _buildChip(rel, brightness),
          ],
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dependsOn.isNotEmpty)
          _buildSection(
            title: 'Depende de',
            items: dependsOn,
            brightness: brightness,
          ),
        if (dependsOn.isNotEmpty && usedBy.isNotEmpty)
          const SizedBox(height: DelfosSpacing.sm),
        if (usedBy.isNotEmpty)
          _buildSection(
            title: 'Usado em',
            items: usedBy,
            brightness: brightness,
          ),
      ],
    );
  }
}
