import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Premium state for a capability that is planned but not yet available.
///
/// Used for future-phase features (real templates, real execution, real
/// connectors, import/export, marketplace, semantic/lineage engines). It
/// signals "planned" clearly and never exposes a functional action.
class FutureReadyState extends StatelessWidget {
  const FutureReadyState({
    required this.title,
    required this.description,
    this.icon = Icons.rocket_launch_outlined,
    this.capabilityLabel = 'Planejado',
    this.note,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;

  /// Short badge label, e.g. "Planejado" or "Fase futura".
  final String capabilityLabel;

  /// Optional extra line explaining the phase/ADR context.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? DelfosColors.purpleDark : DelfosColors.purple;
    final accentSurface =
        dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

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
                  color: accentSurface,
                  borderRadius: BorderRadius.circular(DelfosRadius.md),
                ),
                child: Icon(icon, size: 24, color: accent),
              ),
              const SizedBox(height: DelfosSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DelfosSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: accentSurface,
                  borderRadius: BorderRadius.circular(DelfosRadius.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      size: DelfosIconSizes.xs,
                      color: accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      capabilityLabel.toUpperCase(),
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DelfosSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: DelfosSpacing.xs),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: DelfosSpacing.md),
                Text(
                  note!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
