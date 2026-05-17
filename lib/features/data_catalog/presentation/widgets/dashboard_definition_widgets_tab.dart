import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/query_definition.dart';
import 'dashboard_definition_form_sections.dart';
import 'dashboard_definition_form_widget_state.dart';
import 'dashboard_definition_form_widgets.dart';
import 'dashboard_definition_grid_preview.dart';

/// "Widgets" tab of the dashboard definition form drawer — declarative grid
/// preview and widget editor. Stateless: state is owned by the drawer.
class DashboardDefinitionWidgetsTab extends StatelessWidget {
  const DashboardDefinitionWidgetsTab({
    required this.widgets,
    required this.sections,
    required this.queries,
    required this.layoutColumnsController,
    required this.onAddWidget,
    required this.onRemoveWidget,
    required this.onChanged,
    super.key,
  });

  final List<DashboardWidgetFormState> widgets;
  final List<DashboardSectionFormState> sections;
  final List<QueryDefinition> queries;
  final TextEditingController layoutColumnsController;
  final VoidCallback onAddWidget;
  final ValueChanged<DashboardWidgetFormState> onRemoveWidget;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final columns = int.tryParse(layoutColumnsController.text.trim()) ?? 12;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardGridPreview(
            widgets: widgets,
            columns: columns,
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardWidgetsEditor(
            widgets: widgets,
            sections: sections,
            queries: queries,
            onAdd: onAddWidget,
            onRemove: onRemoveWidget,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
