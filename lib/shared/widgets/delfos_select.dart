import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// An option of a [DelfosSelect].
class DelfosSelectOption<T> {
  const DelfosSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Dropdown selection field of the Design System.
///
/// Identity follows the canonical visual reference
/// (`docs/visual-reference/delfos-app.html`: `.form-row label`, the
/// `.input-text` field family): a bold label, a field on a muted surface with
/// a hairline border, a primary focus/hover border, an error border, and an
/// optional helper / error line below. Light and dark resolve via
/// [Brightness], building on the app-wide `InputDecorationTheme`.
class DelfosSelect<T> extends StatelessWidget {
  const DelfosSelect({
    required this.label,
    required this.options,
    required this.onChanged,
    this.value,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  /// Bold field label rendered above the dropdown (`.form-row label`).
  final String label;

  final List<DelfosSelectOption<T>> options;

  /// A null callback (or [enabled] false) renders the disabled state.
  final ValueChanged<T?>? onChanged;

  final T? value;
  final String? hintText;

  /// Neutral helper line below the field (`.form-row .helper`).
  final String? helperText;

  /// Error line; when set, the border turns to the error color and
  /// [helperText] is suppressed.
  final String? errorText;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = DelfosShellColors.mutedSurface(theme.brightness);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final isEnabled = enabled && onChanged != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isEnabled ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DelfosSpacing.xxs + 2),
        DropdownButtonFormField<T>(
          initialValue: value,
          onChanged: isEnabled ? onChanged : null,
          isExpanded: true,
          icon: Icon(
            Icons.expand_more,
            color: isEnabled ? colors.onSurfaceVariant : colors.outline,
          ),
          style: theme.textTheme.bodyMedium,
          hint: hintText == null
              ? null
              : Text(
                  hintText!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
          decoration: InputDecoration(
            errorText: hasError ? errorText : null,
            helperText: hasError ? null : helperText,
            helperMaxLines: 2,
            errorMaxLines: 2,
            // Surface-muted fill per the mock field family; the app theme
            // already supplies border, radius and dense padding.
            filled: true,
            fillColor: isEnabled
                ? muted
                : muted.withValues(alpha: DelfosOpacity.subtle),
          ),
          items: [
            for (final option in options)
              DropdownMenuItem<T>(
                value: option.value,
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
