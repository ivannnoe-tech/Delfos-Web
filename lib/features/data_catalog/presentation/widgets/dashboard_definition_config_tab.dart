import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';

/// "Config" tab of the dashboard definition form drawer — sanitized JSON
/// metadata and settings. Stateless: controllers are owned by the drawer.
class DashboardDefinitionConfigTab extends StatelessWidget {
  const DashboardDefinitionConfigTab({
    required this.metadataController,
    required this.settingsController,
    super.key,
  });

  final TextEditingController metadataController;
  final TextEditingController settingsController;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardDefinitionFormBlock(
            title: 'JSON seguro',
            description:
                'Metadata e settings sao declarativos e sanitizados antes '
                'de persistir.',
            children: [
              DashboardDefinitionJsonField(
                controller: metadataController,
                label: 'Metadata segura JSON',
                helper: 'Objeto declarativo. Chaves sensiveis serao omitidas.',
                validator: validDashboardDefinitionJsonObject,
              ),
              DashboardDefinitionJsonField(
                controller: settingsController,
                label: 'Settings seguros JSON',
                helper: 'Objeto declarativo. Nao informe segredo.',
                validator: validDashboardDefinitionJsonObject,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
