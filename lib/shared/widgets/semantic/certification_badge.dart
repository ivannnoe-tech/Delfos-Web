import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Premium visual seal for certified assets.
///
/// Visually distinct from standard badges — uses a border, bolder weight, and
/// a gold/primary tint when certified, or a muted neutral look otherwise.
class CertificationBadge extends StatelessWidget {
  const CertificationBadge({
    required this.isCertified,
    this.label,
    this.compact = false,
    this.showTooltip = true,
    super.key,
  });

  final bool isCertified;

  /// Custom label. When `null`, defaults to 'Certificado' or
  /// 'Nao certificado' based on [isCertified].
  final String? label;

  final bool compact;
  final bool showTooltip;

  // ---------------------------------------------------------------------------
  // Color resolution
  // ---------------------------------------------------------------------------

  Color _certifiedFg(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.primaryDark
          : DelfosColors.primary;

  Color _certifiedBg(Brightness brightness) {
    final base = _certifiedFg(brightness);
    return base.withValues(alpha: 0.12);
  }

  Color _certifiedBorder(Brightness brightness) {
    final base = _certifiedFg(brightness);
    return base.withValues(alpha: 0.3);
  }

  Color _uncertifiedFg(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.darkMutedText
          : DelfosColors.lightMutedText;

  Color _uncertifiedBg(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.darkSurfaceMuted
          : DelfosColors.lightSurfaceMuted;

  Color _uncertifiedBorder(Brightness brightness) {
    final base = _uncertifiedFg(brightness);
    return base.withValues(alpha: 0.2);
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    final Color fg;
    final Color bg;
    final Color borderColor;
    final IconData icon;
    final String resolvedLabel;
    final String tooltip;
    final FontWeight weight;

    if (isCertified) {
      fg = _certifiedFg(brightness);
      bg = _certifiedBg(brightness);
      borderColor = _certifiedBorder(brightness);
      icon = Icons.workspace_premium;
      resolvedLabel = label ?? 'Certificado';
      tooltip = 'Ativo certificado — confiavel para uso em dashboards e relatorios';
      weight = FontWeight.w700;
    } else {
      fg = _uncertifiedFg(brightness);
      bg = _uncertifiedBg(brightness);
      borderColor = _uncertifiedBorder(brightness);
      icon = Icons.shield_outlined;
      resolvedLabel = label ?? 'Nao certificado';
      tooltip = 'Este ativo ainda nao foi certificado';
      weight = FontWeight.w500;
    }

    final badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: DelfosSpacing.sm,
        vertical: DelfosSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: compact ? DelfosIconSizes.xs : DelfosIconSizes.sm,
            color: fg,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              resolvedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: weight,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );

    if (!showTooltip) return badge;

    return Tooltip(
      message: tooltip,
      child: badge,
    );
  }
}
