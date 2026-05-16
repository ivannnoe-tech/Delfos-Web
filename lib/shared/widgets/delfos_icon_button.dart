import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Square, low-emphasis icon action of the Design System.
///
/// Mirrors the canonical visual reference (`Base Visual/delfos-app.html`
/// `.icon-btn`): a 36×36 target with a small radius, a muted foreground and a
/// muted-surface hover. Use for secondary/contextual actions.
class DelfosIconButton extends StatelessWidget {
  const DelfosIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.iconSize = 20,
    super.key,
  });

  final IconData icon;

  /// A null callback renders the button in its disabled state.
  final VoidCallback? onPressed;

  final String tooltip;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: iconSize),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: colors.onSurfaceVariant,
        hoverColor: DelfosShellColors.mutedSurface(theme.brightness),
        minimumSize: const Size(36, 36),
        fixedSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
      ),
    );
  }
}
