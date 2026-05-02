import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/application/data_catalog_config_provider.dart';
import '../../application/runtime_providers.dart';
import '../../data/repositories/execution_requests_repository.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_event_dialog.dart';
import 'execution_request_status_badges.dart';

class ExecutionRequestEventsTimeline extends ConsumerStatefulWidget {
  const ExecutionRequestEventsTimeline({
    required this.request,
    super.key,
  });

  final ExecutionRequest request;

  @override
  ConsumerState<ExecutionRequestEventsTimeline> createState() =>
      _ExecutionRequestEventsTimelineState();
}

class _ExecutionRequestEventsTimelineState
    extends ConsumerState<ExecutionRequestEventsTimeline> {
  String _selectedEventType = allFilterValue;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(dataCatalogConfigProvider);
    final query = ExecutionRequestEventsQuery(
      executionRequestId: widget.request.id,
      eventType:
          _selectedEventType == allFilterValue ? null : _selectedEventType,
    );
    final events = ref.watch(executionRequestEventsProvider(query));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DelfosSpacing.sm,
          runSpacing: DelfosSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CatalogBadge(
              label: 'Timeline foundation',
              tone: CatalogBadgeTone.info,
              compact: true,
            ),
            CatalogBadge(
              label: 'Evento administrativo',
              tone: CatalogBadgeTone.neutral,
              compact: true,
            ),
            CatalogBadge(
              label: 'Nao executa runtime real',
              tone: CatalogBadgeTone.warning,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.sm),
        Text(
          'Nenhum conector será chamado. Nenhuma query será executada. Nenhum PDF/Excel/CSV será gerado.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.md),
        Wrap(
          spacing: DelfosSpacing.md,
          runSpacing: DelfosSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String>(
                initialValue: _selectedEventType,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Event type'),
                items: [
                  const DropdownMenuItem(
                    value: allFilterValue,
                    child: Text('Todos'),
                  ),
                  for (final type in executionRequestEventTypes)
                    DropdownMenuItem(value: type, child: Text(type)),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedEventType = value ?? allFilterValue;
                  });
                },
              ),
            ),
            if (config.canCreateExecutionRequests)
              DelfosButton(
                label: 'Registrar evento',
                icon: Icons.add,
                onPressed: () => _createEvent(config),
              )
            else
              Text(
                'Registrar evento exige DELFOS_ACTOR_ROLE=owner, admin ou operator.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        events.when(
          loading: () => const DelfosLoadingState(
            message: 'Carregando timeline foundation',
          ),
          error: (error, stackTrace) => CatalogErrorView(
            error: error,
            onRetry: () =>
                ref.invalidate(executionRequestEventsProvider(query)),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const DelfosEmptyState(
                title: 'Nenhum evento encontrado',
                description:
                    'A timeline foundation ainda nao possui eventos para o filtro selecionado.',
              );
            }
            return _TimelineList(events: items);
          },
        ),
      ],
    );
  }

  Future<void> _createEvent(DataCatalogConfig config) async {
    final result = await showDialog<ExecutionRequestEventFormResult>(
      context: context,
      builder: (context) => const ExecutionRequestEventDialog(),
    );
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(executionRequestsRepositoryProvider)
          .createExecutionRequestEvent(
            executionRequestId: widget.request.id,
            draft: result.toDraft(config.tenantId),
          );
      _invalidateRuntimeData();
    } catch (error) {
      _showSafeMessage(
        _safeErrorMessage(
          error,
          fallback:
              'Nao foi possivel registrar o evento administrativo da timeline.',
        ),
      );
    }
  }

  void _invalidateRuntimeData() {
    ref.invalidate(executionRequestsProvider);
    ref.invalidate(executionRequestDetailProvider(widget.request.id));
    ref.invalidate(
      executionRequestEventsProvider(
        ExecutionRequestEventsQuery(executionRequestId: widget.request.id),
      ),
    );
    if (_selectedEventType != allFilterValue) {
      ref.invalidate(
        executionRequestEventsProvider(
          ExecutionRequestEventsQuery(
            executionRequestId: widget.request.id,
            eventType: _selectedEventType,
          ),
        ),
      );
    }
  }

  void _showSafeMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _TimelineList extends StatelessWidget {
  const _TimelineList({required this.events});

  final List<ExecutionRequestEvent> events;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < events.length; index += 1)
          _TimelineItem(
            event: events[index],
            isLast: index == events.length - 1,
          ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.event,
    required this.isLast,
  });

  final ExecutionRequestEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: DelfosSpacing.xs),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _eventColor(context, event.eventType),
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: isLast ? 0 : DelfosSpacing.md,
            ),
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
                    Wrap(
                      spacing: DelfosSpacing.xs,
                      runSpacing: DelfosSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CatalogBadge(
                          label: _safeDisplay(event.eventType),
                          tone: _eventTone(event.eventType),
                          compact: true,
                        ),
                        if (event.reason == 'dry_run_readiness_checked')
                          const CatalogBadge(
                            label: 'dry_run',
                            tone: CatalogBadgeTone.info,
                            compact: true,
                          ),
                        if (event.previousStatus != null ||
                            event.nextStatus != null)
                          CatalogBadge(
                            label:
                                '${_safeOptionalDisplay(event.previousStatus) ?? '-'} -> ${_safeOptionalDisplay(event.nextStatus) ?? '-'}',
                            tone: executionRequestStatusTone(
                              event.nextStatus ?? '',
                            ),
                            compact: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: DelfosSpacing.xs),
                    CatalogDetailRow(
                      label: 'Criado em',
                      value: event.createdAt,
                    ),
                    CatalogDetailRow(
                      label: 'Actor',
                      value: _safeOptionalDisplay(event.actorId),
                      monospace: true,
                    ),
                    CatalogDetailRow(
                      label: 'Role',
                      value: _safeOptionalDisplay(event.actorRole),
                    ),
                    CatalogDetailRow(
                      label: 'Status anterior',
                      value: _safeOptionalDisplay(event.previousStatus),
                    ),
                    CatalogDetailRow(
                      label: 'Novo status',
                      value: _safeOptionalDisplay(event.nextStatus),
                    ),
                    CatalogDetailRow(
                      label: 'Message',
                      value: _safeOptionalDisplay(event.message),
                    ),
                    CatalogDetailRow(
                      label: 'Reason',
                      value: _safeOptionalDisplay(event.reason),
                    ),
                    const SizedBox(height: DelfosSpacing.xs),
                    CatalogDetailLabel(label: 'Metadata sanitizada'),
                    const SizedBox(height: DelfosSpacing.xxs),
                    CatalogMetadataBlock(
                      values: sanitizeDeclarativeMetadata(event.metadata),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _safeErrorMessage(Object error, {required String fallback}) {
  final appError = error is AppError ? error : null;
  return [
    appError?.message ?? fallback,
    if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
    if (appError?.correlationId != null)
      'Correlation ID: ${appError!.correlationId}',
  ].join('\n');
}

CatalogBadgeTone _eventTone(String eventType) {
  return switch (eventType) {
    'accepted' || 'completed_demo' => CatalogBadgeTone.success,
    'blocked' || 'not_supported' => CatalogBadgeTone.warning,
    'failed' => CatalogBadgeTone.danger,
    'status_changed' => CatalogBadgeTone.info,
    _ => CatalogBadgeTone.neutral,
  };
}

Color _eventColor(BuildContext context, String eventType) {
  final colors = Theme.of(context).colorScheme;
  return switch (_eventTone(eventType)) {
    CatalogBadgeTone.success => DelfosColors.success,
    CatalogBadgeTone.warning => DelfosColors.warning,
    CatalogBadgeTone.danger => colors.error,
    CatalogBadgeTone.info => colors.primary,
    _ => colors.outline,
  };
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
