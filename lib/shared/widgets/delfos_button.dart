import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

enum DelfosButtonVariant {
  primary,
  secondary,
  ghost,
  destructive,
}

class DelfosButton extends StatelessWidget {
  const DelfosButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = DelfosButtonVariant.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final DelfosButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : _ButtonContent(label: label, icon: icon);

    final effectiveOnPressed = isLoading ? null : onPressed;

    // Variants map to Material 3 base buttons that already match the canonical
    // visual reference: filled = solid primary, outlined = surface + border,
    // text = ghost. See docs/visual-reference/delfos-app.html `.btn-*`.
    return switch (variant) {
      DelfosButtonVariant.primary => FilledButton(
          style: _primaryStyle(context),
          onPressed: effectiveOnPressed,
          child: child,
        ),
      DelfosButtonVariant.secondary => OutlinedButton(
          style: ButtonStyle(animationDuration: DelfosDurations.micro),
          onPressed: effectiveOnPressed,
          child: child,
        ),
      DelfosButtonVariant.ghost => TextButton(
          style: ButtonStyle(animationDuration: DelfosDurations.micro),
          onPressed: effectiveOnPressed,
          child: child,
        ),
      DelfosButtonVariant.destructive => FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ).copyWith(
            animationDuration: DelfosDurations.micro,
          ),
          onPressed: effectiveOnPressed,
          child: child,
        ),
    };
  }

  /// Primary fill darkens to `--primary-700` on hover / focus / press,
  /// matching the canonical reference (`.btn-primary:hover`). Disabled falls
  /// back to the [FilledButton] default.
  ButtonStyle _primaryStyle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hovered = colors.brightness == Brightness.dark
        ? DelfosColors.primary700Dark
        : DelfosColors.primary700;

    return ButtonStyle(
      animationDuration: DelfosDurations.micro,
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return null;
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return hovered;
        }
        return colors.primary;
      }),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
