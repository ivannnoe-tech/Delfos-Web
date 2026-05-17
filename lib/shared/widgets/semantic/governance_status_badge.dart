import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Data holder for a governance status visual mapping.
class _StatusMapping {
  const _StatusMapping({
    required this.icon,
    required this.label,
    required this.tone,
    required this.tooltip,
  });

  final IconData icon;
  final String label;
  final String tone;
  final String tooltip;
}

const _statusMap = <String, _StatusMapping>{
  'draft': _StatusMapping(
    icon: Icons.edit_note,
    label: 'Rascunho',
    tone: 'warning',
    tooltip: 'Em elaboracao, nao verificado',
  ),
  'review': _StatusMapping(
    icon: Icons.rate_review,
    label: 'Em Revisao',
    tone: 'info',
    tooltip: 'Aguardando revisao e aprovacao',
  ),
  'verified': _StatusMapping(
    icon: Icons.verified_user,
    label: 'Verificado',
    tone: 'success',
    tooltip: 'Verificado por responsavel',
  ),
  'certified': _StatusMapping(
    icon: Icons.workspace_premium,
    label: 'Certificado',
    tone: 'primary',
    tooltip: 'Certificado e confiavel para uso',
  ),
  'deprecated': _StatusMapping(
    icon: Icons.warning_amber,
    label: 'Deprecado',
    tone: 'danger',
    tooltip: 'Nao recomendado para novos usos',
  ),
  'archived': _StatusMapping(
    icon: Icons.archive,
    label: 'Arquivado',
    tone: 'neutral',
    tooltip: 'Removido do uso ativo',
  ),
  'active': _StatusMapping(
    icon: Icons.check_circle,
    label: 'Ativo',
    tone: 'success',
    tooltip: 'Disponivel e em uso',
  ),
  'inactive': _StatusMapping(
    icon: Icons.pause_circle,
    label: 'Inativo',
    tone: 'neutral',
    tooltip: 'Temporariamente desativado',
  ),
};

const _fallback = _StatusMapping(
  icon: Icons.help_outline,
  label: 'Desconhecido',
  tone: 'neutral',
  tooltip: 'Status nao reconhecido',
);

/// Consistent visual badge for governance lifecycle status.
///
/// Renders a tonal container with icon + label following the same pattern as
/// [DelfosBadge] and [CatalogBadge]. The tone is derived from the status
/// string using an internal mapping.
class GovernanceStatusBadge extends StatelessWidget {
  const GovernanceStatusBadge({
    required this.status,
    this.compact = false,
    this.showTooltip = true,
    super.key,
  });

  final String status;
  final bool compact;
  final bool showTooltip;

  // ---------------------------------------------------------------------------
  // Static helpers
  // ---------------------------------------------------------------------------

  /// PT-BR label for the given governance [status].
  static String labelFor(String status) =>
      (_statusMap[status.toLowerCase()] ?? _fallback).label;

  /// Icon for the given governance [status].
  static IconData iconFor(String status) =>
      (_statusMap[status.toLowerCase()] ?? _fallback).icon;

  /// Returns `true` for statuses that deserve extra attention (`draft`,
  /// `deprecated`).
  static bool isWarningStatus(String status) {
    final key = status.toLowerCase();
    return key == 'draft' || key == 'deprecated';
  }

  // ---------------------------------------------------------------------------
  // Color resolution — mirrors DelfosBadge / CatalogBadge pattern
  // ---------------------------------------------------------------------------

  static Color _foreground(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      'primary' => dark ? DelfosColors.primaryDark : DelfosColors.primary,
      'success' => dark ? DelfosColors.successDark : DelfosColors.success,
      'warning' => dark ? DelfosColors.warningDark : DelfosColors.warning,
      'danger' => dark ? DelfosColors.dangerDark : DelfosColors.danger,
      'info' => dark ? DelfosColors.infoDark : DelfosColors.info,
      _ => dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _background(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      'primary' => dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      'success' =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      'warning' =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      'danger' =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      'info' =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      _ => dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final mapping = _statusMap[status.toLowerCase()] ?? _fallback;
    final brightness = Theme.of(context).brightness;
    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);

    final badge = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: Container(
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
            Icon(mapping.icon, size: DelfosIconSizes.xs, color: fg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                mapping.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!showTooltip) return badge;

    return Tooltip(
      message: mapping.tooltip,
      child: badge,
    );
  }
}
