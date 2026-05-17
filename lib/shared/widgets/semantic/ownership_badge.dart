import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Role of an asset owner, driving icon, label and tonal appearance.
enum OwnershipRole { owner, steward, reviewer }

/// Shows ownership / stewardship of a data asset.
///
/// Handles both "known owner" (`ownerName` provided) and
/// "owner not defined" (`ownerName` is null) states with distinct
/// visual treatments.
class OwnershipBadge extends StatelessWidget {
  const OwnershipBadge({
    required this.ownerName,
    this.role = OwnershipRole.owner,
    this.lastUpdated,
    this.compact = false,
    super.key,
  });

  /// Name of the owner; `null` renders the "not defined" state.
  final String? ownerName;

  /// Semantic role — drives icon, label and tonal surface.
  final OwnershipRole role;

  /// Optional ISO-8601 date string shown in the tooltip.
  final String? lastUpdated;

  /// When `true`, omits the role label and uses tighter padding.
  final bool compact;

  // ---------------------------------------------------------------------------
  // Role metadata
  // ---------------------------------------------------------------------------

  IconData get _roleIcon => switch (role) {
        OwnershipRole.owner => Icons.person,
        OwnershipRole.steward => Icons.admin_panel_settings,
        OwnershipRole.reviewer => Icons.rate_review,
      };

  String get _roleLabel => switch (role) {
        OwnershipRole.owner => 'Responsável',
        OwnershipRole.steward => 'Curador',
        OwnershipRole.reviewer => 'Revisor',
      };

  // ---------------------------------------------------------------------------
  // Theme-aware colors
  // ---------------------------------------------------------------------------

  Color _foreground(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (role) {
      OwnershipRole.owner => dark ? DelfosColors.infoDark : DelfosColors.info,
      OwnershipRole.steward =>
        dark ? DelfosColors.purpleDark : DelfosColors.purple,
      OwnershipRole.reviewer =>
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  Color _background(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (role) {
      OwnershipRole.owner =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      OwnershipRole.steward =>
        dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface,
      OwnershipRole.reviewer =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }

  // ---------------------------------------------------------------------------
  // Tooltip text
  // ---------------------------------------------------------------------------

  String get _tooltip {
    if (ownerName == null) {
      return 'Nenhum $_roleLabel atribuído a este ativo';
    }
    final base = '$_roleLabel: $ownerName';
    if (lastUpdated != null) {
      return '$base\nÚltima atualização: ${_formatDate(lastUpdated!)}';
    }
    return base;
  }

  /// Best-effort ISO date formatting without `intl`.
  static String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Tooltip(
      message: _tooltip,
      child: ownerName != null
          ? _buildDefined(brightness)
          : _buildUndefined(brightness),
    );
  }

  /// Renders the "known owner" state.
  Widget _buildDefined(Brightness brightness) {
    final fg = _foreground(brightness);
    final bg = _background(brightness);

    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_roleIcon, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: compact
                ? _nameText(fg)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _roleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fg.withValues(alpha: DelfosOpacity.subtle),
                          fontSize: 10,
                          height: 1.3,
                        ),
                      ),
                      _nameText(fg),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _nameText(Color fg) {
    return Text(
      ownerName!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: fg,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    );
  }

  /// Renders the "owner not defined" state with a muted/warning look
  /// and dashed-like border.
  Widget _buildUndefined(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final mutedFg =
        dark ? DelfosColors.warningDark : DelfosColors.warning;
    final borderColor = mutedFg.withValues(alpha: 0.2);
    final bg = dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;

    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_off, size: DelfosIconSizes.xs, color: mutedFg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              _undefinedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: mutedFg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _undefinedLabel => switch (role) {
        OwnershipRole.owner => 'Responsável não definido',
        OwnershipRole.steward => 'Curador não definido',
        OwnershipRole.reviewer => 'Revisor não definido',
      };
}
