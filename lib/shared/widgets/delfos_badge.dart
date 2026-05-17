import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Semantic tone of a [DelfosBadge], driving its foreground and tinted
/// background. Mirrors the badge tones in the canonical visual reference
/// (`docs/visual-reference/delfos-app.html` `.badge.*`).
enum DelfosBadgeTone { neutral, primary, success, warning, danger, info }

/// Compact tonal pill used to label status and metadata across the product.
/// Fades in on mount for a premium feel.
class DelfosBadge extends StatelessWidget {
  const DelfosBadge({
    required this.label,
    this.icon,
    this.tone = DelfosBadgeTone.neutral,
    this.showDot = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final DelfosBadgeTone tone;

  /// Renders a small status dot before the label (mockup `.badge .dot`).
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = _foreground(colors);
    final background = _background(colors);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: DelfosDurations.fast,
      curve: DelfosCurves.enterCurve,
      builder: (context, opacity, child) => Opacity(
        opacity: opacity,
        child: child,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DelfosSpacing.xs,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDot) ...[
              _Dot(color: foreground),
              const SizedBox(width: DelfosSpacing.xxs),
            ],
            if (icon != null) ...[
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: DelfosSpacing.xxs),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _foreground(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (tone) {
      DelfosBadgeTone.neutral => colors.onSurfaceVariant,
      DelfosBadgeTone.primary => colors.primary,
      DelfosBadgeTone.success =>
        dark ? DelfosColors.successDark : DelfosColors.success,
      DelfosBadgeTone.warning =>
        dark ? DelfosColors.warningDark : DelfosColors.warning,
      DelfosBadgeTone.danger => colors.error,
      DelfosBadgeTone.info => colors.tertiary,
    };
  }

  /// Solid tonal background from the canonical reference (`.badge.*`), instead
  /// of a translucent foreground — keeps contrast stable in both themes.
  Color _background(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (tone) {
      DelfosBadgeTone.neutral =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
      DelfosBadgeTone.primary =>
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      DelfosBadgeTone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      DelfosBadgeTone.warning =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      DelfosBadgeTone.danger =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      DelfosBadgeTone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
    };
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
