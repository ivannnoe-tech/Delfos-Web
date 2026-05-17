import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Centered, focused-decision dialog of the Design System.
///
/// The canonical visual reference (`docs/visual-reference/delfos-app.html`)
/// has no dedicated `.modal` class; this widget reuses the reference surface
/// treatment shared by `.card` and `.drawer` — a base surface with a hairline
/// border, a discrete shadow, a consistent radius and a head / body / foot
/// split. The body scrolls when content overflows. Light and dark resolve via
/// [Brightness], building on the app-wide `DialogTheme`.
///
/// Use [DelfosModal.show] to present it.
class DelfosModal extends StatelessWidget {
  const DelfosModal({
    required this.title,
    required this.child,
    this.subtitle,
    this.actions = const [],
    this.onClose,
    this.maxWidth = 480,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Scrollable body content.
  final Widget child;

  /// Footer actions, aligned to the trailing edge.
  final List<Widget> actions;

  /// Called by the header close button. When null the button is hidden.
  final VoidCallback? onClose;

  final double maxWidth;

  /// Presents [modal] as a centered, barrier-dismissible dialog with a
  /// scale-in + fade transition.
  ///
  /// Returns the value the modal was popped with, if any.
  static Future<T?> show<T>(
    BuildContext context, {
    required DelfosModal modal,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: DelfosDurations.normal,
      pageBuilder: (_, __, ___) => modal,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedForward = CurvedAnimation(
          parent: animation,
          curve: DelfosCurves.defaultCurve,
        );
        final curvedReverse = CurvedAnimation(
          parent: secondaryAnimation,
          curve: DelfosCurves.exitCurve,
        );
        final scale = Tween(begin: 0.95, end: 1.0).animate(curvedForward);
        final dismissScale =
            Tween(begin: 1.0, end: 0.97).animate(curvedReverse);

        return FadeTransition(
          opacity: curvedForward,
          child: ScaleTransition(
            scale: scale,
            child: ScaleTransition(
              scale: dismissScale,
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasFooter = actions.isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.all(DelfosSpacing.lg),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          // Cap height so the body — not the dialog — scrolls.
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Head — title/subtitle + optional close, divided from the body.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DelfosSpacing.lg,
                DelfosSpacing.lg,
                DelfosSpacing.sm,
                DelfosSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // The title is the accessible heading of the dialog,
                        // so assistive tech announces what the modal is for.
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      tooltip: 'Fechar',
                      icon: const Icon(Icons.close, size: 20),
                      visualDensity: VisualDensity.compact,
                      onPressed: onClose,
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            // Body — scrolls when content overflows the capped height.
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DelfosSpacing.lg),
                child: child,
              ),
            ),
            // Foot — trailing-aligned actions on a muted surface.
            if (hasFooter) ...[
              Divider(height: 1, color: colors.outlineVariant),
              Container(
                color: DelfosShellColors.mutedSurface(theme.brightness),
                padding: const EdgeInsets.symmetric(
                  horizontal: DelfosSpacing.lg,
                  vertical: DelfosSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: DelfosSpacing.sm),
                      actions[i],
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
