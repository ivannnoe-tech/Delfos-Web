import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_button.dart';

/// Semantic tone of a premium state's icon chip.
enum PremiumStateTone { neutral, primary, info, success }

/// A primary call-to-action for a premium state.
class PremiumStateAction {
  const PremiumStateAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = DelfosButtonVariant.primary,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final DelfosButtonVariant variant;
}

/// Premium empty state — a clear, action-oriented "no data yet" card.
///
/// Used when an asset list is genuinely empty (not filtered). Answers what
/// the user is seeing, why, and the safe declarative next step.
class PremiumEmptyState extends StatelessWidget {
  const PremiumEmptyState({
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.tone = PremiumStateTone.neutral,
    this.actions = const [],
    this.footnote,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final PremiumStateTone tone;
  final List<PremiumStateAction> actions;

  /// Optional declarative/phase-safe footnote rendered below the actions.
  final Widget? footnote;

  @override
  Widget build(BuildContext context) {
    return PremiumStateShell(
      tone: tone,
      icon: icon,
      title: title,
      description: description,
      actions: actions,
      footnote: footnote,
    );
  }
}

/// Filtered empty state — shown when data exists but active filters or a
/// search query removed every result. Always offers a way out.
class FilteredEmptyState extends StatelessWidget {
  const FilteredEmptyState({
    required this.onClearFilters,
    this.title = 'Nenhum resultado para os filtros atuais',
    this.description =
        'Existem dados nesta lista, mas a busca ou os filtros ativos '
            'removeram todos os itens.',
    this.activeFiltersLabel,
    super.key,
  });

  final VoidCallback onClearFilters;
  final String title;
  final String description;

  /// Optional human summary of the active filters (e.g. "Status: draft").
  final String? activeFiltersLabel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

    return PremiumStateShell(
      tone: PremiumStateTone.info,
      icon: Icons.filter_alt_off_outlined,
      title: title,
      description: description,
      actions: [
        PremiumStateAction(
          label: 'Limpar filtros',
          icon: Icons.filter_alt_off_outlined,
          onPressed: onClearFilters,
          variant: DelfosButtonVariant.secondary,
        ),
      ],
      footnote: activeFiltersLabel == null
          ? null
          : Text(
              'Filtros ativos: $activeFiltersLabel',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
    );
  }
}

/// Shared bordered card shell for premium states — tonal icon chip,
/// hierarchical text, trailing actions and an optional footnote.
class PremiumStateShell extends StatelessWidget {
  const PremiumStateShell({
    required this.tone,
    required this.icon,
    required this.title,
    required this.description,
    this.actions = const [],
    this.footnote,
    super.key,
  });

  final PremiumStateTone tone;
  final IconData icon;
  final String title;
  final String description;
  final List<PremiumStateAction> actions;
  final Widget? footnote;

  static Color _chipBackground(PremiumStateTone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      PremiumStateTone.neutral =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
      PremiumStateTone.primary =>
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      PremiumStateTone.info =>
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      PremiumStateTone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
    };
  }

  static Color _iconColor(PremiumStateTone tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      PremiumStateTone.neutral =>
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
      PremiumStateTone.primary =>
        dark ? DelfosColors.primaryDark : DelfosColors.primary,
      PremiumStateTone.info => dark ? DelfosColors.infoDark : DelfosColors.info,
      PremiumStateTone.success =>
        dark ? DelfosColors.successDark : DelfosColors.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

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
                  color: _chipBackground(tone, brightness),
                  borderRadius: BorderRadius.circular(DelfosRadius.md),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: _iconColor(tone, brightness),
                ),
              ),
              const SizedBox(height: DelfosSpacing.md),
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
              if (actions.isNotEmpty) ...[
                const SizedBox(height: DelfosSpacing.lg),
                Wrap(
                  spacing: DelfosSpacing.sm,
                  runSpacing: DelfosSpacing.xs,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final action in actions)
                      DelfosButton(
                        label: action.label,
                        icon: action.icon,
                        onPressed: action.onPressed,
                        variant: action.variant,
                      ),
                  ],
                ),
              ],
              if (footnote != null) ...[
                const SizedBox(height: DelfosSpacing.md),
                footnote!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
