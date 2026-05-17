import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_button.dart';

/// Premium permission state — explains *why* an action or screen is blocked
/// and offers a safe alternative when one exists.
///
/// Avoids raw "access denied" copy: it names the reason (role, phase) in
/// plain language so the user understands the context.
class PermissionExplanationState extends StatelessWidget {
  const PermissionExplanationState({
    required this.title,
    required this.description,
    this.contextLabel,
    this.icon = Icons.lock_outline,
    this.alternativeActionLabel,
    this.onAlternativeAction,
    super.key,
  });

  final String title;
  final String description;

  /// Short chip explaining the gating context, e.g. "Perfil: viewer" or
  /// "Fase 1 — Foundation".
  final String? contextLabel;

  final IconData icon;

  /// Optional safe alternative (e.g. "Voltar ao catálogo").
  final String? alternativeActionLabel;
  final VoidCallback? onAlternativeAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final chipBg =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final hasAlternative =
        alternativeActionLabel != null && onAlternativeAction != null;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          padding: const EdgeInsets.all(DelfosSpacing.xl),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(DelfosRadius.md),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(DelfosRadius.md),
                ),
                child: Icon(icon, size: 24, color: mutedColor),
              ),
              const SizedBox(height: DelfosSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (contextLabel != null) ...[
                const SizedBox(height: DelfosSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DelfosSpacing.xs,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(DelfosRadius.sm),
                  ),
                  child: Text(
                    contextLabel!,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: DelfosSpacing.xs),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (hasAlternative) ...[
                const SizedBox(height: DelfosSpacing.lg),
                DelfosButton(
                  label: alternativeActionLabel!,
                  icon: Icons.arrow_back,
                  onPressed: onAlternativeAction,
                  variant: DelfosButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
