import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/application/data_catalog_config_provider.dart';
import '../../application/runtime_providers.dart';
import '../../data/repositories/execution_requests_repository.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_event_dialog.dart';
import 'execution_request_timeline_item.dart';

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
        _TimelineFoundationHeader(),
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

class _TimelineFoundationHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DelfosSpacing.sm,
          runSpacing: DelfosSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: const [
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
          'Eventos registram historico administrativo seguro. Nenhum conector, query, export, worker, fila, cache ou scheduler e acionado pela timeline.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _TimelineList extends StatelessWidget {
  const _TimelineList({required this.events});

  final List<ExecutionRequestEvent> events;

  @override
  Widget build(BuildContext context) {
    final sorted = [...events]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Eventos mais recentes primeiro.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        for (var index = 0; index < sorted.length; index += 1)
          ExecutionRequestTimelineItem(
            event: sorted[index],
            isLast: index == sorted.length - 1,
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
