import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Single-line (or multi-line) text field of the Design System.
///
/// Identity follows the canonical visual reference
/// (`docs/visual-reference/delfos-app.html`: `.form-row label`,
/// `.input-text`, `.form-row .helper`): a bold field label, a field on a
/// muted surface with a hairline border, a primary focus ring, and a helper /
/// error line below. Light and dark resolve via [Brightness], building on the
/// app-wide `InputDecorationTheme`.
class DelfosInput extends StatelessWidget {
  const DelfosInput({
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.obscureText = false,
    this.maxLines = 1,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.autofocus = false,
    super.key,
  });

  /// Bold field label rendered above the input (`.form-row label`).
  final String label;

  final TextEditingController? controller;
  final String? hintText;

  /// Neutral helper line below the field (`.form-row .helper`).
  final String? helperText;

  /// Error line below the field; when set, the border turns to the error
  /// color and [helperText] is suppressed.
  final String? errorText;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// A disabled field is non-interactive and visually dimmed.
  final bool enabled;

  final bool obscureText;

  /// Use a value > 1 (or null) for a resizable multi-line field.
  final int? maxLines;

  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = DelfosShellColors.mutedSurface(theme.brightness);
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: enabled ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DelfosSpacing.xxs + 2),
        TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          enabled: enabled,
          obscureText: obscureText,
          autofocus: autofocus,
          maxLines: obscureText ? 1 : maxLines,
          keyboardType: keyboardType,
          style: theme.textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: hasError ? errorText : null,
            // Helper is hidden while an error is shown to avoid a double line.
            helperText: hasError ? null : helperText,
            helperMaxLines: 2,
            errorMaxLines: 2,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            // Surface-muted fill per the mock field family; the app theme
            // already supplies border, radius and dense padding.
            filled: true,
            fillColor: enabled
                ? muted
                : muted.withValues(alpha: DelfosOpacity.subtle),
          ),
        ),
      ],
    );
  }
}
