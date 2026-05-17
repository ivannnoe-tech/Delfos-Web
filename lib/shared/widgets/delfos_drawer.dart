import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Side panel of the Design System for contextual editing / detail.
///
/// Identity follows the canonical visual reference
/// (`docs/visual-reference/delfos-app.html`: `.drawer`, `.drawer-head`,
/// `.drawer-body`, `.drawer-foot`, `.drawer-close`): a right-anchored panel on
/// the base surface, a hairline left border, a discrete shadow, a head with a
/// title and a close action, a scrollable body and an optional muted-surface
/// foot. Light and dark resolve via [Brightness].
///
/// Use [DelfosDrawer.show] to present it as a sliding end-side panel.
class DelfosDrawer extends StatelessWidget {
  const DelfosDrawer({
    required this.title,
    required this.child,
    required this.onClose,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.width = 560,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Optional leading visual in the head (e.g. a tonal icon chip).
  final Widget? leading;

  /// Scrollable body content.
  final Widget child;

  /// Footer actions, aligned to the trailing edge.
  final List<Widget> actions;

  /// Called by the header close button.
  final VoidCallback onClose;

  final double width;

  /// Presents [drawer] as a sliding end-side panel over a dimmed scrim.
  ///
  /// Returns the value the drawer was popped with, if any.
  static Future<T?> show<T>(
    BuildContext context, {
    required DelfosDrawer drawer,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Fechar painel',
      barrierColor: const Color(0x73000000),
      transitionDuration: DelfosDurations.normal,
      pageBuilder: (_, __, ___) => Align(
        alignment: Alignment.centerRight,
        child: drawer,
      ),
      transitionBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasFooter = actions.isNotEmpty;

    return Material(
      color: colors.surface,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            // `max-width: 95vw` in the reference — never wider than the screen.
            maxWidth: MediaQuery.sizeOf(context).width * 0.95,
          ),
          child: SizedBox(
            width: width,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Head — leading + title/subtitle + close action.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DelfosSpacing.lg,
                      DelfosSpacing.lg,
                      DelfosSpacing.sm,
                      DelfosSpacing.lg,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: DelfosSpacing.md),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // The title is the accessible heading of the
                              // panel, announced by assistive technology.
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
                  // Body — scrolls independently of head / foot.
                  Expanded(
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
          ),
        ),
      ),
    );
  }
}
