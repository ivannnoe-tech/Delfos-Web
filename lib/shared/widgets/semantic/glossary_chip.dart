import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Business glossary term chip with tooltip.
///
/// When [description] is provided, renders a tonal purple chip with the
/// term and a tooltip showing its definition. When `null`, renders a
/// muted "future placeholder" state with a small *futuro* suffix.
class GlossaryChip extends StatelessWidget {
  const GlossaryChip({
    required this.term,
    this.description,
    this.onTap,
    this.compact = false,
    super.key,
  });

  /// The business term displayed on the chip (e.g. 'Faturamento').
  final String term;

  /// Short definition; `null` activates the future-placeholder state.
  final String? description;

  /// Optional tap handler — adds InkWell with hover effect when set.
  final VoidCallback? onTap;

  /// Tighter horizontal padding when `true`.
  final bool compact;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final defined = description != null;

    final chip = _buildChip(brightness, defined);

    return Tooltip(
      message: defined ? description! : 'Conceito de glossário — definição futura',
      child: onTap != null ? _wrapTappable(chip) : chip,
    );
  }

  Widget _wrapTappable(Widget child) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DelfosRadius.xl),
        child: child,
      ),
    );
  }

  Widget _buildChip(Brightness brightness, bool defined) {
    final dark = brightness == Brightness.dark;

    final Color bg;
    final Color fg;
    final double iconOpacity;

    if (defined) {
      bg = dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface;
      fg = dark ? DelfosColors.purpleDark : DelfosColors.purple;
      iconOpacity = 1.0;
    } else {
      bg = dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;
      fg = dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
      iconOpacity = DelfosOpacity.subtle;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
        vertical: DelfosSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.xl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: iconOpacity,
            child: Icon(
              Icons.menu_book,
              size: DelfosIconSizes.xs,
              color: fg,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              term,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
          if (!defined) ...[
            const SizedBox(width: 4),
            Text(
              'futuro',
              style: TextStyle(
                color: fg,
                fontSize: 10,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
