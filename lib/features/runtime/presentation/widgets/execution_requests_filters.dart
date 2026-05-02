import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/application/data_catalog_config_provider.dart';
import '../../domain/execution_request.dart';

class ExecutionRequestsFilters extends StatelessWidget {
  const ExecutionRequestsFilters({
    required this.config,
    required this.searchController,
    required this.items,
    required this.filteredCount,
    required this.selectedKind,
    required this.selectedStatus,
    required this.selectedMode,
    required this.onSearchChanged,
    required this.onKindSelected,
    required this.onStatusSelected,
    required this.onModeSelected,
    required this.onCreatePressed,
    super.key,
  });

  final DataCatalogConfig config;
  final TextEditingController searchController;
  final List<ExecutionRequest> items;
  final int filteredCount;
  final String selectedKind;
  final String selectedStatus;
  final String selectedMode;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onKindSelected;
  final ValueChanged<String> onStatusSelected;
  final ValueChanged<String> onModeSelected;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (config.canCreateExecutionRequests) ...[
          Align(
            alignment: Alignment.centerRight,
            child: DelfosButton(
              label: 'Nova solicitação',
              icon: Icons.add,
              onPressed: onCreatePressed,
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
        ] else ...[
          Text(
            config.executionRequestMutationMessage,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
        ],
        CatalogToolbar(
          searchController: searchController,
          searchHint: 'Buscar por requestKey, id ou referência',
          onSearchChanged: onSearchChanged,
          resultLabel: '$filteredCount de ${items.length} resultados',
          filters: [
            CatalogFilterChips(
              label: 'Kind',
              selectedValue: selectedKind,
              options: buildFilterOptions(
                items.map((item) => item.kind),
                allLabel: 'Todos',
              ),
              onSelected: onKindSelected,
            ),
            CatalogFilterChips(
              label: 'Status',
              selectedValue: selectedStatus,
              options: buildFilterOptions(
                items.map((item) => item.status),
                allLabel: 'Todos',
              ),
              onSelected: onStatusSelected,
            ),
            CatalogFilterChips(
              label: 'Mode',
              selectedValue: selectedMode,
              options: buildFilterOptions(
                items.map((item) => item.mode),
                allLabel: 'Todos',
              ),
              onSelected: onModeSelected,
            ),
          ],
        ),
      ],
    );
  }
}
