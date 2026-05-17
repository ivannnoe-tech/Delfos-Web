import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_button.dart';

/// Semantic tone of a state's icon chip, driving the chip background and the
/// icon foreground. Mirrors the tonal surfaces of the canonical visual
/// reference (`docs/visual-reference/delfos-app.html`: `--*-bg`).
enum _StateTone { neutral, primary, danger, success }

class DelfosLoadingState extends StatelessWidget {
  const DelfosLoadingState({
    this.message = 'Carregando informações',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return _StateContainer(
      tone: _StateTone.primary,
      icon: SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: colors.primary,
        ),
      ),
      title: message,
    );
  }
}

class DelfosEmptyState extends StatelessWidget {
  const DelfosEmptyState({
    required this.title,
    this.description,
    super.key,
  });

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return _StateContainer(
      tone: _StateTone.neutral,
      icon: Icon(
        Icons.inbox_outlined,
        size: 24,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: title,
      description: description,
    );
  }
}

class DelfosErrorState extends StatelessWidget {
  const DelfosErrorState({
    required this.title,
    this.description,
    this.requestId,
    this.correlationId,
    this.onRetry,
    super.key,
  });

  final String title;
  final String? description;
  final String? requestId;
  final String? correlationId;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return _StateContainer(
      tone: _StateTone.danger,
      icon: Icon(
        Icons.error_outline,
        size: 24,
        color: Theme.of(context).colorScheme.error,
      ),
      title: title,
      description: [
        description,
        if (requestId != null) 'Request ID: $requestId',
        if (correlationId != null) 'Correlation ID: $correlationId',
      ].whereType<String>().join('\n'),
      action: onRetry == null
          ? null
          : DelfosButton(
              label: 'Tentar novamente',
              icon: Icons.refresh,
              onPressed: onRetry,
              variant: DelfosButtonVariant.secondary,
            ),
    );
  }
}

class DelfosPermissionState extends StatelessWidget {
  const DelfosPermissionState({super.key});

  @override
  Widget build(BuildContext context) {
    return _StateContainer(
      tone: _StateTone.neutral,
      icon: Icon(
        Icons.lock_outline,
        size: 24,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: 'Acesso indisponível',
      description:
          'Sua conta não possui permissão para visualizar este recurso.',
    );
  }
}

class DelfosConfigurationState extends StatelessWidget {
  const DelfosConfigurationState({
    this.description =
        'Revise a configuração necessária antes de carregar os dados.',
    super.key,
  });

  final String description;

  @override
  Widget build(BuildContext context) {
    return _StateContainer(
      tone: _StateTone.neutral,
      icon: Icon(
        Icons.tune_outlined,
        size: 24,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: 'Configuração incompleta',
      description: description,
    );
  }
}

/// Canonical success state — the dedicated widget for the `success` state
/// (previously rendered inline). See `docs/layout-base-reference.md` §3.9.
class DelfosSuccessState extends StatelessWidget {
  const DelfosSuccessState({
    required this.title,
    this.description,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).colorScheme.brightness == Brightness.dark;

    return _StateContainer(
      tone: _StateTone.success,
      icon: Icon(
        Icons.check_circle_outline,
        size: 24,
        color: dark ? DelfosColors.successDark : DelfosColors.success,
      ),
      title: title,
      description: description,
      action: action,
    );
  }
}

/// Clean bordered state card with a tonal icon chip, hierarchical text and a
/// trailing-aligned optional action. Surface treatment follows the canonical
/// visual reference (`.card` + `--*-bg` tonal chips).
class _StateContainer extends StatelessWidget {
  const _StateContainer({
    required this.tone,
    required this.icon,
    required this.title,
    this.description,
    this.action,
  });

  final _StateTone tone;
  final Widget icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
              // Tonal icon chip — a soft square that frames the glyph.
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _chipBackground(theme.brightness),
                  borderRadius: BorderRadius.circular(DelfosRadius.md),
                ),
                child: icon,
              ),
              const SizedBox(height: DelfosSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (description != null && description!.isNotEmpty) ...[
                const SizedBox(height: DelfosSpacing.xs),
                Text(
                  description!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: DelfosSpacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _chipBackground(Brightness brightness) {
    final dark = brightness == Brightness.dark;

    return switch (tone) {
      _StateTone.neutral => DelfosShellColors.mutedSurface(brightness),
      _StateTone.primary =>
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      _StateTone.danger =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      _StateTone.success =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
    };
  }
}

/// Compact inline loader for in-panel/section loading — a small themed
/// spinner with an optional label. Use instead of a raw
/// [CircularProgressIndicator] inside sections, drawers and detail panels.
class DelfosInlineLoader extends StatelessWidget {
  const DelfosInlineLoader({this.label, this.size = 18, super.key});

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: size,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: theme.colorScheme.primary,
          ),
        ),
        if (label != null && label!.isNotEmpty) ...[
          const SizedBox(width: DelfosSpacing.xs),
          Flexible(
            child: Text(
              label!,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
