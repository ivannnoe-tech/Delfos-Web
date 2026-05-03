import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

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
            description: primaryExecutionRequestReference(request),
            isSelected: selected?.id == request.id,
            onTap: () => onSelected(request.id),
            badges: executionRequestBadges(request),
            metrics: [
              CatalogMetric(
                label: 'Tipo',
                value: executionRequestKindLabel(request.kind),
              ),
              CatalogMetric(
                label: 'Status',
                value: executionRequestStatusLabel(request.status),
              ),
              CatalogMetric(
                label: 'Modo',
                value: executionRequestModeLabel(request.mode),
              ),
            ],
          ),
      ],
    );
  }
}
