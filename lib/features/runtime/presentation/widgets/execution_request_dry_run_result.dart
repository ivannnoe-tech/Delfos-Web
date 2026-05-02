import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/application/data_catalog_config_provider.dart';
import '../../application/runtime_providers.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_dry_run.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_status_badges.dart';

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
        _DryRunSummary(result: result),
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
        CatalogDetailRow(label: 'Message', value: _safeDisplay(result.message)),
        CatalogDetailRow(label: 'Reason', value: _safeDisplay(result.reason)),
        const SizedBox(height: DelfosSpacing.sm),
        _ReadinessItems(
          title: 'Checks',
          emptyLabel: 'Nenhum check declarado.',
          items: result.checks,
          tone: CatalogBadgeTone.success,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        _ReadinessItems(
          title: 'Warnings',
          emptyLabel: 'Nenhum warning declarado.',
          items: result.warnings,
          tone: CatalogBadgeTone.warning,
        ),
        const SizedBox(height: DelfosSpacing.sm),
        _ReadinessItems(
          title: 'Blockers',
          emptyLabel: 'Nenhum blocker declarado.',
          items: result.blockers,
          tone: CatalogBadgeTone.danger,
        ),
      ],
    );
  }
}

class _DryRunSummary extends StatelessWidget {
  const _DryRunSummary({required this.result});

  final ExecutionRequestDryRunResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ready = result.ready;
    final readyTone = ready == null
        ? CatalogBadgeTone.neutral
        : ready
            ? CatalogBadgeTone.success
            : CatalogBadgeTone.warning;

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
              'Resultado do dry-run administrativo',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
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
                  tone: readyTone,
                  compact: true,
                ),
                CatalogBadge(
                  label: result.recommendedStatus.isEmpty
                      ? 'recommendedStatus não informado'
                      : _safeDisplay(result.recommendedStatus),
                  tone: executionRequestStatusTone(result.recommendedStatus),
                  compact: true,
                ),
                CatalogBadge(
                  label: result.mode.isEmpty
                      ? 'mode não informado'
                      : _safeDisplay(result.mode),
                  tone: executionRequestModeTone(result.mode),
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

class _ReadinessItems extends StatelessWidget {
  const _ReadinessItems({
    required this.title,
    required this.emptyLabel,
    required this.items,
    required this.tone,
  });

  final String title;
  final String emptyLabel;
  final List<ExecutionRequestReadinessItem> items;
  final CatalogBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CatalogDetailLabel(label: title),
        Text(
          '${items.length} item(ns) declarativo(s).',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        if (items.isEmpty)
          Text(
            emptyLabel,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          )
        else
          Column(
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outlineVariant),
                      borderRadius: BorderRadius.circular(DelfosRadius.sm),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(DelfosSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CatalogBadge(
                            label: _safeDisplay(item.code),
                            tone: tone,
                            compact: true,
                          ),
                          const SizedBox(height: DelfosSpacing.xs),
                          CatalogDetailRow(
                            label: 'Message',
                            value: _safeDisplay(item.message),
                          ),
                          CatalogDetailRow(
                            label: 'Target',
                            value: _safeOptionalDisplay(item.target),
                            monospace: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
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
              'Não executa runtime real. Nenhum conector será chamado. Nenhuma query será executada. Nenhum PDF/Excel/CSV será gerado.',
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

String _safeDisplay(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}

String? _safeOptionalDisplay(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  return _safeDisplay(normalized);
}
