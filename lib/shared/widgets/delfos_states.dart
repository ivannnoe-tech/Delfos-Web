import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_button.dart';

class DelfosLoadingState extends StatelessWidget {
  const DelfosLoadingState({
    this.message = 'Carregando informações',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return _StateContainer(
      icon: const CircularProgressIndicator(),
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
      icon: Icon(
        Icons.inbox_outlined,
        size: 40,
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
      icon: Icon(
        Icons.error_outline,
        size: 40,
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
      icon: Icon(
        Icons.lock_outline,
        size: 40,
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
      icon: Icon(
        Icons.tune_outlined,
        size: 40,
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
      icon: Icon(
        Icons.check_circle_outline,
        size: 40,
        color: dark ? DelfosColors.successDark : DelfosColors.success,
      ),
      title: title,
      description: description,
      action: action,
    );
  }
}

class _StateContainer extends StatelessWidget {
  const _StateContainer({
    required this.icon,
    required this.title,
    this.description,
    this.action,
  });

  final Widget icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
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
              icon,
              const SizedBox(height: DelfosSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (description != null) ...[
                const SizedBox(height: DelfosSpacing.xs),
                Text(
                  description!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: DelfosSpacing.md),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
