import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_sections.dart';

/// "Layout" tab of the dashboard definition form drawer — declarative grid
/// configuration and sections. Stateless: state is owned by the drawer.
class DashboardDefinitionLayoutTab extends StatelessWidget {
  const DashboardDefinitionLayoutTab({
    required this.layoutType,
    required this.layoutColumnsController,
    required this.layoutGap,
    required this.layoutDensity,
    required this.onLayoutTypeChanged,
    required this.onGapChanged,
    required this.onDensityChanged,
    required this.sections,
    required this.onAddSection,
    required this.onRemoveSection,
    super.key,
  });

  final String layoutType;
  final TextEditingController layoutColumnsController;
  final String? layoutGap;
  final String? layoutDensity;
  final ValueChanged<String> onLayoutTypeChanged;
  final ValueChanged<String?> onGapChanged;
  final ValueChanged<String?> onDensityChanged;
  final List<DashboardSectionFormState> sections;
  final VoidCallback onAddSection;
  final ValueChanged<DashboardSectionFormState> onRemoveSection;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardDefinitionFormBlock(
            title: 'Layout',
            description:
                'Configuracao declarativa de grade. Nao representa runtime '
                'real.',
            children: [
              Wrap(
                spacing: DelfosSpacing.md,
                runSpacing: DelfosSpacing.sm,
                children: [
                  SizedBox(
                    width: 190,
                    child: DashboardDefinitionSelectField(
                      label: 'Tipo',
                      value: layoutType,
                      values: dashboardDefinitionLayoutTypes,
                      onChanged: onLayoutTypeChanged,
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: layoutColumnsController,
                      decoration: const InputDecoration(labelText: 'Colunas'),
                      keyboardType: TextInputType.number,
                      validator: validDashboardDefinitionOptionalColumns,
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: DashboardDefinitionNullableSelectField(
                      label: 'Gap',
                      value: layoutGap,
                      values: dashboardDefinitionLayoutGaps,
                      onChanged: onGapChanged,
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DashboardDefinitionNullableSelectField(
                      label: 'Densidade',
                      value: layoutDensity,
                      values: dashboardDefinitionLayoutDensities,
                      onChanged: onDensityChanged,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardSectionsEditor(
            sections: sections,
            onAdd: onAddSection,
            onRemove: onRemoveSection,
          ),
        ],
      ),
    );
  }
}
