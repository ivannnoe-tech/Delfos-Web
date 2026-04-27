import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/error/app_error.dart';
import '../../../shared/layout/delfos_page_scaffold.dart';
import '../../../shared/widgets/delfos_badge.dart';
import '../../../shared/widgets/delfos_button.dart';
import '../../../shared/widgets/delfos_card.dart';
import '../../../shared/widgets/delfos_states.dart';
import '../application/api_status_provider.dart';
import '../domain/api_health_status.dart';

class ApiStatusPage extends ConsumerWidget {
  const ApiStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(apiHealthStatusProvider);

    return DelfosPageScaffold(
      title: 'Status da API',
      description: 'Verificação básica da API configurada para este ambiente.',
      actions: [
        DelfosButton(
          label: 'Atualizar',
          icon: Icons.refresh,
          onPressed: () => ref.invalidate(apiHealthStatusProvider),
          variant: DelfosButtonVariant.secondary,
        ),
      ],
      child: status.when(
        loading: () => const SizedBox(
          height: 320,
          child: DelfosLoadingState(message: 'Consultando API'),
        ),
        error: (error, stackTrace) => SizedBox(
          height: 360,
          child: _ApiStatusError(
            error: error,
            onRetry: () => ref.invalidate(apiHealthStatusProvider),
          ),
        ),
        data: (data) => _ApiStatusSuccess(status: data),
      ),
    );
  }
}

class _ApiStatusSuccess extends StatelessWidget {
  const _ApiStatusSuccess({required this.status});

  final ApiHealthStatus status;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = status.isHealthy ? 'Disponível' : 'Indisponível';
    final badgeIcon =
        status.isHealthy ? Icons.check_circle_outline : Icons.error_outline;

    return DelfosCard(
      title: 'Conexão configurada',
      trailing: DelfosBadge(
        label: badgeLabel,
        icon: badgeIcon,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(status.message),
          const SizedBox(height: 16),
          _StatusRow(label: 'Base URL', value: AppConfig.apiBaseUrl),
          _StatusRow(label: 'Health path', value: AppConfig.apiHealthPath),
          if (status.service != null)
            _StatusRow(label: 'Serviço', value: status.service!),
          if (status.version != null)
            _StatusRow(label: 'Versão', value: status.version!),
        ],
      ),
    );
  }
}

class _ApiStatusError extends StatelessWidget {
  const _ApiStatusError({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError ? error as AppError : null;

    return DelfosErrorState(
      title: 'Não foi possível consultar a API',
      description: appError?.message ??
          'Verifique se a API está rodando e se API_URL foi configurada.',
      requestId: appError?.requestId,
      correlationId: appError?.correlationId,
      onRetry: onRetry,
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Expanded(
            child: SelectableText(value),
          ),
        ],
      ),
    );
  }
}
