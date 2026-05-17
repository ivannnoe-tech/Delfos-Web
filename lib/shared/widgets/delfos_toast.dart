import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Semantic tone of a [DelfosToast], driving the icon, accent strip and the
/// soft tonal surface. Mirrors the `.demo-notice` tones of the canonical
/// visual reference (`docs/visual-reference/delfos-app.html`).
enum DelfosToastTone { info, success, warning, danger }

/// Transient, theme-aware feedback message of the Design System. Rendered
/// through [ScaffoldMessenger] as a floating toast: a light surface card with
/// a hairline border, a left accent strip, a tonal icon and an optional title
/// and dismiss button.
///
/// Visual feedback never renders secrets, tokens, passwords, admin keys or
/// connection strings — callers are responsible for passing already sanitized
/// messages (see `docs/frontend-error-handling.md`).
///
/// See `docs/layout-base-reference.md` §5.2 (Fase F) — standardized feedback.
class DelfosToast {
  const DelfosToast._();

  /// Safe default visible duration for a transient toast.
  static const defaultDuration = Duration(seconds: 4);

  /// Shows a toast with [message]. Any visible toast is replaced.
  ///
  /// [title] is an optional emphasized lead line; [actionLabel]/[onAction]
  /// render a single inline action when both are provided; [showClose]
  /// renders a dismiss button.
  static void show(
    BuildContext context, {
    required String message,
    DelfosToastTone tone = DelfosToastTone.info,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    bool showClose = true,
    Duration duration = defaultDuration,
  }) {
    final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
    messenger.showSnackBar(
      _snackBar(
        message: message,
        tone: tone,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        showClose: showClose,
        duration: duration,
        onClose: messenger.hideCurrentSnackBar,
      ),
    );
  }

  /// Convenience helper for a success toast.
  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
  }) =>
      show(
        context,
        message: message,
        tone: DelfosToastTone.success,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
      );

  /// Convenience helper for an informational toast.
  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
  }) =>
      show(
        context,
        message: message,
        tone: DelfosToastTone.info,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
      );

  /// Convenience helper for a warning toast.
  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
  }) =>
      show(
        context,
        message: message,
        tone: DelfosToastTone.warning,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
      );

  /// Convenience helper for an error toast.
  static void showError(
    BuildContext context, {
    required String message,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
  }) =>
      show(
        context,
        message: message,
        tone: DelfosToastTone.danger,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
      );

  static SnackBar _snackBar({
    required String message,
    required DelfosToastTone tone,
    required String? title,
    required String? actionLabel,
    required VoidCallback? onAction,
    required bool showClose,
    required Duration duration,
    required VoidCallback onClose,
  }) {
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      duration: duration,
      content: TweenAnimationBuilder<Offset>(
        tween: Tween(begin: const Offset(1, 0), end: Offset.zero),
        duration: DelfosDurations.normal,
        curve: DelfosCurves.defaultCurve,
        builder: (context, offset, child) => FractionalTranslation(
          translation: offset,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: DelfosDurations.normal,
            curve: DelfosCurves.defaultCurve,
            builder: (context, opacity, child) => Opacity(
              opacity: opacity,
              child: child,
            ),
            child: child,
          ),
        ),
        child: _DelfosToastBody(
          message: message,
          tone: tone,
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
          showClose: showClose,
          onClose: onClose,
        ),
      ),
    );
  }
}

class _DelfosToastBody extends StatelessWidget {
  const _DelfosToastBody({
    required this.message,
    required this.tone,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.showClose,
    required this.onClose,
  });

  final String message;
  final DelfosToastTone tone;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showClose;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final accent = _accent(colors, dark);
    final hasAction = actionLabel != null && onAction != null;

    // The toast is a live region so assistive tech announces transient
    // feedback as it appears, without stealing focus.
    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(DelfosRadius.md),
            boxShadow: DelfosShadows.card,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(DelfosRadius.md),
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left accent strip — the `.demo-notice` border-left
                  // language. Purely decorative: kept out of the semantics
                  // tree so screen readers do not announce it as content.
                  ExcludeSemantics(
                    child: Container(width: 3, color: accent),
                  ),
                  Flexible(
                    child: Container(
                      color: _surface(dark),
                      padding: const EdgeInsets.symmetric(
                        horizontal: DelfosSpacing.md,
                        vertical: DelfosSpacing.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(_icon, size: 18, color: accent),
                          ),
                          const SizedBox(width: DelfosSpacing.sm),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (title != null && title!.isNotEmpty) ...[
                                  Text(
                                    title!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight: DelfosTypography.labelWeight,
                                    ),
                                  ),
                                  const SizedBox(height: DelfosSpacing.xxs),
                                ],
                                Text(
                                  message,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (hasAction) ...[
                            const SizedBox(width: DelfosSpacing.sm),
                            _ToastAction(
                              label: actionLabel!,
                              accent: accent,
                              onPressed: () {
                                onClose();
                                onAction!();
                              },
                            ),
                          ],
                          if (showClose) ...[
                            const SizedBox(width: DelfosSpacing.xxs),
                            _ToastCloseButton(
                              color: colors.onSurfaceVariant,
                              onPressed: onClose,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData get _icon => switch (tone) {
        DelfosToastTone.info => Icons.info_outline,
        DelfosToastTone.success => Icons.check_circle_outline,
        DelfosToastTone.warning => Icons.warning_amber_outlined,
        DelfosToastTone.danger => Icons.error_outline,
      };

  Color _accent(ColorScheme colors, bool dark) {
    return switch (tone) {
      DelfosToastTone.info => dark ? DelfosColors.infoDark : DelfosColors.info,
      DelfosToastTone.success =>
        dark ? DelfosColors.successDark : DelfosColors.success,
      DelfosToastTone.warning =>
        dark ? DelfosColors.warningDark : DelfosColors.warning,
      DelfosToastTone.danger => colors.error,
    };
  }

  /// Soft tonal surface behind the message — the `--*-bg` language of the
  /// canonical reference. Light enough to keep [ColorScheme.onSurface]
  /// readable in both themes.
  Color _surface(bool dark) {
    return switch (tone) {
      DelfosToastTone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      DelfosToastTone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      DelfosToastTone.warning =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      DelfosToastTone.danger =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
    };
  }
}

class _ToastAction extends StatelessWidget {
  const _ToastAction({
    required this.label,
    required this.accent,
    required this.onPressed,
  });

  final String label;
  final Color accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: accent,
        padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.xs),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: DelfosTypography.labelWeight,
            ),
      ),
      child: Text(label),
    );
  }
}

class _ToastCloseButton extends StatelessWidget {
  const _ToastCloseButton({required this.color, required this.onPressed});

  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Fechar',
      icon: const Icon(Icons.close, size: 16),
      color: color,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
    );
  }
}
