import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

/// Execution-requests list aligned to the canonical visual reference
/// `.entity-row` (`docs/visual-reference/delfos-app.html` `data-page="runtime"`):
/// a tonal icon-wrap keyed to status, a title with a single status badge, a
/// mono request id / kind line and an inline meta-line with reference, actor
/// and timestamp. No logic, no displayed contract change.
class ExecutionRequestsList extends StatelessWidget {
  const ExecutionRequestsList({
    required this.items,
    required this.filtered,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<ExecutionRequest> items;
  final List<ExecutionRequest> filtered;
  final ExecutionRequest? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return CatalogEntityList(
      emptyTitle: items.isEmpty
          ? 'Nenhuma solicitação encontrada'
          : 'Nenhuma solicitação corresponde aos filtros',
      emptyDescription: items.isEmpty
          ? 'Registre solicitações declarativas para runtime futuro.'
          : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
      children: [
        for (final request in filtered)
          CatalogEntityCard(
            title: request.requestKey.isEmpty ? request.id : request.requestKey,
            subtitle: request.id,
            keyMono: '${request.id} · kind: ${request.kind}',
            leadingIcon: executionRequestStatusIcon(request.status),
            leadingTone: executionRequestStatusTone(request.status),
            isSelected: selected?.id == request.id,
            onTap: () => onSelected(request.id),
            onTrailingAction: () => onSelected(request.id),
            trailingActionTooltip: 'Abrir solicitação',
            badges: [
              CatalogBadge(
                label: executionRequestStatusLabel(request.status),
                tone: executionRequestStatusTone(request.status),
              ),
            ],
            metaItems: executionRequestMetaItems(request),
          ),
      ],
    );
  }
}
