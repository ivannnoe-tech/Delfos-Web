import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/tokens.dart';

class DelfosSidebar extends StatelessWidget {
  const DelfosSidebar({
    required this.collapsed,
    required this.onToggle,
    super.key,
  });

  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final width = collapsed ? 80.0 : 256.0;

    return AnimatedContainer(
      width: width,
      duration: DelfosDurations.normal,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(DelfosSpacing.md),
              child: Row(
                children: [
                  const _BrandMark(),
                  if (!collapsed) ...[
                    const SizedBox(width: DelfosSpacing.sm),
                    Expanded(
                      child: Text(
                        AppConfig.appName,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                  IconButton(
                    tooltip:
                        collapsed ? 'Expandir navegação' : 'Recolher navegação',
                    icon: Icon(
                      collapsed
                          ? Icons.keyboard_double_arrow_right
                          : Icons.keyboard_double_arrow_left,
                    ),
                    onPressed: onToggle,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(DelfosSpacing.sm),
                children: [
                  _SidebarItem(
                    icon: Icons.dashboard_outlined,
                    label: 'Início',
                    path: AppRoutes.home.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.monitor_heart_outlined,
                    label: 'Status da API',
                    path: AppRoutes.apiStatus.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.cable_outlined,
                    label: 'Fontes',
                    path: AppRoutes.connections.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.key_outlined,
                    label: 'Credenciais',
                    path: AppRoutes.credentials.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.account_tree_outlined,
                    label: 'De-Para',
                    path: AppRoutes.fieldMappings.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.storage_outlined,
                    label: 'Datasets',
                    path: AppRoutes.datasets.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.manage_search_outlined,
                    label: 'Queries',
                    path: AppRoutes.queryDefinitions.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.dashboard_customize_outlined,
                    label: 'Dashboards',
                    path: AppRoutes.dashboardDefinitions.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.description_outlined,
                    label: 'Relatórios',
                    path: AppRoutes.reportDefinitions.path,
                    collapsed: collapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.playlist_add_check_circle_outlined,
                    label: 'Execuções',
                    path: AppRoutes.executionRequests.path,
                    collapsed: collapsed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.path,
    required this.collapsed,
  });

  final IconData icon;
  final String label;
  final String path;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final selected = GoRouterState.of(context).uri.path == path;

    return Tooltip(
      message: collapsed ? label : '',
      child: ListTile(
        selected: selected,
        leading: Icon(icon),
        title: collapsed ? null : Text(label),
        minLeadingWidth: 24,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        onTap: () => context.go(path),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          Icons.insights,
          color: Theme.of(context).colorScheme.onPrimary,
          size: 22,
        ),
      ),
    );
  }
}
