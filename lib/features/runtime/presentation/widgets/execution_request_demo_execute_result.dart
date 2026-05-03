import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/application/data_catalog_config_provider.dart';
import '../../application/runtime_providers.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_demo_execute.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_demo_result_view.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

class ExecutionRequestDemoExecuteSection extends ConsumerStatefulWidget {
  const ExecutionRequestDemoExecuteSection({
    required this.request,
    required this.mutationMessage,
    super.key,
  });

  final ExecutionRequest request;
  final String mutationMessage;

  @override
  ConsumerState<ExecutionRequestDemoExecuteSection> createState() =>
      _ExecutionRequestDemoExecuteSectionState();
}

class _ExecutionRequestDemoExecuteSectionState
    extends ConsumerState<ExecutionRequestDemoExecuteSection> {
  ExecutionRequestDemoExecuteResult? _result;
  String? _errorMessage;
  bool _loading = false;

  @override
  void didUpdateWidget(covariant ExecutionRequestDemoExecuteSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.id != widget.request.id) {
      _result = null;
      _errorMessage = null;
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(dataCatalogConfigProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _DemoExecuteFoundationNotice(),
        const SizedBox(height: DelfosSpacing.sm),
        if (config.canCreateExecutionRequests)
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DelfosButton(
                label: 'Executar demo controlado',
                icon: Icons.play_circle_outline,
                isLoading: _loading,
                onPressed: _loading ? null : _runDemoExecute,
                variant: DelfosButtonVariant.secondary,
              ),
              if (_loading)
                Text(
                  'Gerando somente resultado fictício controlado.',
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
          _DemoExecuteError(message: _errorMessage!),
        ],
        if (_result != null) ...[
          const SizedBox(height: DelfosSpacing.md),
          ExecutionRequestDemoExecuteResultView(result: _result!),
        ],
      ],
    );
  }

  Future<void> _runDemoExecute() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final result = await ref
          .read(executionRequestDemoExecuteActionProvider)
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

class ExecutionRequestDemoExecuteResultView extends StatelessWidget {
  const ExecutionRequestDemoExecuteResultView({
    required this.result,
    super.key,
  });

  final ExecutionRequestDemoExecuteResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DemoExecuteSummary(result: result),
        const SizedBox(height: DelfosSpacing.sm),
        CatalogDetailRow(
          label: 'Request',
          value: _safeDisplay(result.executionRequestId),
          monospace: true,
        ),
        CatalogDetailRow(
          label: 'Request key',
          value: _safeDisplay(result.requestKey),
        ),
        CatalogDetailRow(label: 'Kind', value: _safeDisplay(result.kind)),
        CatalogDetailRow(label: 'Status', value: _safeDisplay(result.status)),
        CatalogDetailRow(
          label: 'Generated at',
          value: _safeDisplay(result.generatedAt),
        ),
        CatalogDetailRow(label: 'Summary', value: _safeDisplay(result.summary)),
        CatalogDetailRow(label: 'Message', value: _safeDisplay(result.message)),
        CatalogDetailRow(label: 'Reason', value: _safeDisplay(result.reason)),
        const SizedBox(height: DelfosSpacing.sm),
        ExecutionRequestDemoResultContent(result: result.demoResult),
      ],
    );
  }
}

class _DemoExecuteSummary extends StatelessWidget {
  const _DemoExecuteSummary({required this.result});

  final ExecutionRequestDemoExecuteResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ready = result.ready;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result.status == 'blocked'
                  ? 'Demo bloqueada pela readiness'
                  : 'Resultado da execução demo controlada',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              result.status == 'blocked'
                  ? 'A foundation não gerou demoResult porque encontrou blockers declarativos.'
                  : 'Resultado fictício gerado pela foundation. Nenhum conector real ou fonte de cliente foi acessado.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
            Wrap(
              spacing: DelfosSpacing.xs,
              runSpacing: DelfosSpacing.xs,
              children: [
                CatalogBadge(
                  label: ready == null
                      ? 'ready não informado'
                      : ready
                          ? 'ready=true'
                          : 'ready=false',
                  tone: readinessTone(
                    blockers: result.blockersCount ?? 0,
                    warnings: result.warningsCount ?? 0,
                  ),
                  compact: true,
                ),
                CatalogBadge(
                  label: result.status.isEmpty
                      ? 'status não informado'
                      : '${executionRequestStatusLabel(result.status)} (${_safeDisplay(result.status)})',
                  tone: executionRequestStatusTone(result.status),
                  compact: true,
                ),
                CatalogBadge(
                  label: result.mode.isEmpty
                      ? 'mode não informado'
                      : 'mode=${_safeDisplay(result.mode)}',
                  tone: executionRequestModeTone(result.mode),
                  compact: true,
                ),
                CatalogBadge(
                  label: _countLabel('checksCount', result.checksCount),
                  tone: CatalogBadgeTone.success,
                  compact: true,
                ),
                CatalogBadge(
                  label: _countLabel('warningsCount', result.warningsCount),
                  tone: CatalogBadgeTone.warning,
                  compact: true,
                ),
                CatalogBadge(
                  label: _countLabel('blockersCount', result.blockersCount),
                  tone: CatalogBadgeTone.danger,
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoExecuteFoundationNotice extends StatelessWidget {
  const _DemoExecuteFoundationNotice();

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
              'Execução demo controlada',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Resultado fictício. Não executa query real. Nenhum conector será chamado. Nenhuma fonte de cliente será acessada. Nenhum PDF/Excel/CSV real será gerado.',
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

class _DemoExecuteError extends StatelessWidget {
  const _DemoExecuteError({required this.message});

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
        'Não foi possível executar a demo controlada da solicitação.',
    if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
    if (appError?.correlationId != null)
      'Correlation ID: ${appError!.correlationId}',
  ].join('\n');
}

String _countLabel(String label, int? value) {
  return value == null ? '$label não informado' : '$label=$value';
}

String _safeDisplay(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}
