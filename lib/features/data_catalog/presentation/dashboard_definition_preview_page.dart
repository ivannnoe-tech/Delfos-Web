import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../shared/layout/delfos_page_scaffold.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import 'widgets/dashboard_preview_demo_panel.dart';

class DashboardDefinitionPreviewPage extends StatelessWidget {
  const DashboardDefinitionPreviewPage({
    required this.dashboardDefinitionId,
    super.key,
  });

  final String dashboardDefinitionId;

  @override
  Widget build(BuildContext context) {
    return DelfosPageScaffold(
      title: 'Dashboard Preview Demo',
      description:
          'Preview em tela cheia com dados demonstrativos gerados pela API.',
      actions: [
        DelfosButton(
          label: 'Voltar para dashboards',
          icon: Icons.arrow_back,
          onPressed: () => context.go(AppRoutes.dashboardDefinitions.path),
          variant: DelfosButtonVariant.secondary,
        ),
      ],
      child: DashboardPreviewContent(
        dashboardDefinitionId: dashboardDefinitionId,
      ),
    );
  }
}
