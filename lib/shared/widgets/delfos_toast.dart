import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Semantic tone of a [DelfosToast].
enum DelfosToastTone { info, success, warning, danger }

/// Transient feedback message of the Design System. Rendered through
/// [ScaffoldMessenger] as a floating, theme-aware toast.
///
/// See `docs/layout-base-reference.md` §3.10 — standardized feedback.
class DelfosToast {
  const DelfosToast._();

  /// Shows a toast with [message]. Any visible toast is replaced.
  static void show(
    BuildContext context, {
    required String message,
    DelfosToastTone tone = DelfosToastTone.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(_snackBar(context, message, tone, duration));
  }

  static SnackBar _snackBar(
    BuildContext context,
    String message,
    DelfosToastTone tone,
    Duration duration,
  ) {
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      duration: duration,
      content: _DelfosToastBody(message: message, tone: tone),
    );
  }
}

class _DelfosToastBody extends StatelessWidget {
  const _DelfosToastBody({required this.message, required this.tone});

  final String message;
  final DelfosToastTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = _accent(colors);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.md,
        vertical: DelfosSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: accent.withValues(alpha: DelfosOpacity.selected)),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        boxShadow: DelfosShadows.card,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 18, color: accent),
          const SizedBox(width: DelfosSpacing.sm),
          Flexible(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  IconData get _icon => switch (tone) {
        DelfosToastTone.info => Icons.info_outline,
        DelfosToastTone.success => Icons.check_circle_outline,
        DelfosToastTone.warning => Icons.warning_amber_outlined,
        DelfosToastTone.danger => Icons.error_outline,
      };

  Color _accent(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;

    return switch (tone) {
      DelfosToastTone.info => colors.primary,
      DelfosToastTone.success =>
        dark ? DelfosColors.successDark : DelfosColors.success,
      DelfosToastTone.warning =>
        dark ? DelfosColors.warningDark : DelfosColors.warning,
      DelfosToastTone.danger => colors.error,
    };
  }
}
