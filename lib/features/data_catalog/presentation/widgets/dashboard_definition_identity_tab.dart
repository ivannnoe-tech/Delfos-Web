import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_query_summary.dart';

/// "Identidade" tab of the dashboard definition form drawer. Stateless:
/// controllers and selection state are owned by the drawer.
class DashboardDefinitionIdentityTab extends StatelessWidget {
  const DashboardDefinitionIdentityTab({
    required this.dashboardKeyController,
    required this.nameController,
    required this.descriptionController,
    required this.tagsController,
    required this.status,
    required this.visibility,
    required this.onStatusChanged,
    required this.onVisibilityChanged,
    super.key,
  });

  final TextEditingController dashboardKeyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController tagsController;
  final String status;
  final String visibility;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String> onVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DashboardDefinitionScopeNotice(),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'Identidade',
            description: 'Campos estaveis usados para catalogo, permissoes e '
                'referencia futura.',
            children: [
              TextFormField(
                controller: dashboardKeyController,
                decoration: const InputDecoration(
                  labelText: 'Dashboard key',
                  helperText: 'Chave estavel, ex: sales_dashboard.',
                ),
                validator: validDashboardDefinitionStableKey,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: requiredDashboardDefinitionText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Descricao'),
                maxLines: 2,
                validator: optionalDashboardDefinitionSafeText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.md,
                runSpacing: DelfosSpacing.sm,
                children: [
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Status',
                      value: status,
                      values: dashboardDefinitionStatuses,
                      onChanged: onStatusChanged,
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Visibilidade',
                      value: visibility,
                      values: dashboardDefinitionVisibilities,
                      onChanged: onVisibilityChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags',
                  helperText: 'Chaves estaveis separadas por virgula; tags '
                      'sensiveis sao omitidas.',
                ),
                validator: validDashboardDefinitionTags,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
