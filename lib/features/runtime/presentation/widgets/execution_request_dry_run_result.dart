import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/application/data_catalog_config_provider.dart';
import '../../application/runtime_providers.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_dry_run.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_readiness_result_widgets.dart';

class ExecutionRequestDryRunSection extends ConsumerStatefulWidget {
  const ExecutionRequestDryRunSection({
    required this.request,
    required this.mutationMessage,
    super.key,
  });

  final ExecutionRequest request;
  final String mutationMessage;

  @override
  ConsumerState<ExecutionRequestDryRunSection> createState() =>
      _ExecutionRequestDryRunSectionState();
}

class _ExecutionRequestDryRunSectionState
    extends ConsumerState<ExecutionRequestDryRunSection> {
  ExecutionRequestDryRunResult? _result;
  String? _errorMessage;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(dataCatalogConfigProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _DryRunFoundationNotice(),
        const SizedBox(height: DelfosSpacing.sm),
        if (config.canCreateExecutionRequests)
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DelfosButton(
                label: 'Verificar prontidão',
                icon: Icons.fact_check_outlined,
                isLoading: _loading,
                onPressed: _loading ? null : _runDryRun,
                variant: DelfosButtonVariant.secondary,
              ),
              if (_loading)
                Text(
                  'Verificando somente contratos declarativos.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
            ],
          )
        else
          Text(
            widget.mutationMessage,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        if (_errorMessage != null) ...[
          const SizedBox(height: DelfosSpacing.sm),
          _DryRunError(message: _errorMessage!),
        ],
        if (_result != null) ...[
          const SizedBox(height: DelfosSpacing.md),
          ExecutionRequestDryRunResultView(result: _result!),
        ],
      ],
    );
  }

  Future<void> _runDryRun() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final result = await ref
          .read(executionRequestDryRunActionProvider)
          .run(widget.request.id);
      if (!mounted) {
        return;
      }
      setState(() => _result = result);
      _invalidateRuntimeData();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _errorMessage = _safeErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _invalidateRuntimeData() {
    ref.invalidate(executionRequestsProvider);
    ref.invalidate(executionRequestDetailProvider(widget.request.id));
    for (final eventType in [null, ...executionRequestEventTypes]) {
      ref.invalidate(
        executionRequestEventsProvider(
          ExecutionRequestEventsQuery(
            executionRequestId: widget.request.id,
            eventType: eventType,
          ),
        ),
      );
    }
  }
}

class ExecutionRequestDryRunResultView extends StatelessWidget {
  const ExecutionRequestDryRunResultView({
    required this.result,
    super.key,
  });

  final ExecutionRequestDryRunResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExecutionRequestReadinessOverview(result: result),
        const SizedBox(height: DelfosSpacing.sm),
        CatalogDetailRow(
          label: 'Request',
          value: result.executionRequestId,
          monospace: true,
        ),
        CatalogDetailRow(label: 'Request key', value: result.requestKey),
        CatalogDetailRow(label: 'Kind', value: result.kind),
        CatalogDetailRow(label: 'Message', value: result.message),
        CatalogDetailRow(label: 'Reason', value: result.reason),
        const SizedBox(height: DelfosSpacing.sm),
        ExecutionRequestReadinessItems(
          title: 'Blockers',
          emptyLabel: 'Nenhum blocker declarado.',
          items: result.blockers,
          tone: CatalogBadgeTone.danger,
          icon: Icons.report_problem_outlined,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        ExecutionRequestReadinessItems(
          title: 'Warnings',
          emptyLabel: 'Nenhum warning declarado.',
          items: result.warnings,
          tone: CatalogBadgeTone.warning,
          icon: Icons.warning_amber_outlined,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        ExecutionRequestReadinessItems(
          title: 'Checks aprovados',
          emptyLabel: 'Nenhum check declarado.',
          items: result.checks,
          tone: CatalogBadgeTone.success,
          icon: Icons.check_circle_outline,
        ),
      ],
    );
  }
}

class _DryRunFoundationNotice extends StatelessWidget {
  const _DryRunFoundationNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dry-run administrativo',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Valida readiness declarativa a partir dos contratos ja salvos. Nao executa runtime real, query, conector, credencial, export, worker, fila, cache ou scheduler.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DryRunError extends StatelessWidget {
  const _DryRunError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.error),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onErrorContainer,
              ),
        ),
      ),
    );
  }
}

String _safeErrorMessage(Object error) {
  final appError = error is AppError ? error : null;
  return [
    appError?.message ??
        'Não foi possível verificar a prontidão declarativa do dry-run.',
    if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
    if (appError?.correlationId != null)
      'Correlation ID: ${appError!.correlationId}',
  ].join('\n');
}
