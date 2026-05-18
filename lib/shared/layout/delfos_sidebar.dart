import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/tokens.dart';

/// A single navigation destination in the sidebar.
class _NavEntry {
  const _NavEntry(this.icon, this.label, this.path);

  final IconData icon;
  final String label;
  final String path;
}

/// A labelled group of navigation destinations (mockup `.nav-section`).
class _NavGroup {
  const _NavGroup(this.section, this.entries);

  final String section;
  final List<_NavEntry> entries;
}

/// Navigation grouped to match the canonical visual reference
/// (`docs/visual-reference/delfos-app.html`). Only routes that exist today
/// are listed — administration entries from the mockup are future scope.
List<_NavGroup> _navGroups() => [
      _NavGroup('Visão geral', [
        _NavEntry(Icons.dashboard_outlined, 'Início', AppRoutes.home.path),
        _NavEntry(
          Icons.summarize_outlined,
          'Relatórios',
          AppRoutes.reportDefinitions.path,
        ),
        _NavEntry(
          Icons.monitor_heart_outlined,
          'Status da API',
          AppRoutes.apiStatus.path,
        ),
      ]),
      _NavGroup('Dados', [
        _NavEntry(Icons.cable_outlined, 'Fontes', AppRoutes.connections.path),
        _NavEntry(
          Icons.key_outlined,
          'Credenciais',
          AppRoutes.credentials.path,
        ),
        _NavEntry(
          Icons.account_tree_outlined,
          'De-Para',
          AppRoutes.fieldMappings.path,
        ),
      ]),
      _NavGroup('Modelagem', [
        _NavEntry(Icons.storage_outlined, 'Datasets', AppRoutes.datasets.path),
        _NavEntry(
          Icons.manage_search_outlined,
          'Queries',
          AppRoutes.queryDefinitions.path,
        ),
        _NavEntry(
          Icons.dashboard_customize_outlined,
          'Dashboards',
          AppRoutes.dashboardDefinitions.path,
        ),
        _NavEntry(
          Icons.schema_outlined,
          'Camada Semântica',
          AppRoutes.semanticModels.path,
        ),
      ]),
      _NavGroup('Execução', [
        _NavEntry(
          Icons.playlist_add_check_circle_outlined,
          'Execuções',
          AppRoutes.executionRequests.path,
        ),
      ]),
    ];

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
    final colors = Theme.of(context).colorScheme;

    return AnimatedContainer(
      width: width,
      duration: DelfosDurations.normal,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _SidebarHeader(collapsed: collapsed, onToggle: onToggle),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(
                  left: DelfosSpacing.sm,
                  right: DelfosSpacing.sm,
                  bottom: DelfosSpacing.md,
                ),
                children: [
                  for (final group in _navGroups()) ...[
                    if (collapsed)
                      const SizedBox(height: DelfosSpacing.md)
                    else
                      _NavSectionLabel(group.section),
                    for (final entry in group.entries)
                      _SidebarItem(entry: entry, collapsed: collapsed),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            _SidebarFooter(collapsed: collapsed),
          ],
        ),
      ),
    );
  }
}

/// Sidebar footer with the session/user card (mockup `.sidebar-footer`).
/// Foundation-safe: it shows the local session, never a secret.
class _SidebarFooter extends StatelessWidget {
  const _SidebarFooter({required this.collapsed});

  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final role = AppConfig.delfosActorRole.trim();

    return Padding(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(DelfosSpacing.xs),
        decoration: BoxDecoration(
          color: DelfosShellColors.mutedSurface(theme.brightness),
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        child: Row(
          mainAxisAlignment:
              collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            const _SessionAvatar(),
            if (!collapsed) ...[
              const SizedBox(width: DelfosSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sessão local',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      role.isEmpty
                          ? 'Ambiente local'
                          : 'Ambiente local · $role',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.unfold_more,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SessionAvatar extends StatelessWidget {
  const _SessionAvatar();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.secondary],
        ),
      ),
      child: Icon(Icons.person_outline, size: 18, color: colors.onPrimary),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({required this.collapsed, required this.onToggle});

  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    // Collapsed rail (80px) cannot fit the brand mark and the toggle button
    // side by side — show only the toggle, centered.
    if (collapsed) {
      return SizedBox(
        height: 64,
        child: Center(
          child: IconButton(
            tooltip: 'Expandir navegação',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_double_arrow_right),
            onPressed: onToggle,
          ),
        ),
      );
    }

    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.md),
        child: Row(
          children: [
            const _BrandMark(),
            const SizedBox(width: DelfosSpacing.sm),
            Expanded(
              child: Text(
                AppConfig.appName,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Recolher navegação',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.keyboard_double_arrow_left),
              onPressed: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavSectionLabel extends StatelessWidget {
  const _NavSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DelfosSpacing.sm,
        DelfosSpacing.md,
        DelfosSpacing.sm,
        DelfosSpacing.xs,
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({required this.entry, required this.collapsed});

  final _NavEntry entry;
  final bool collapsed;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = GoRouterState.of(context).uri.path == widget.entry.path;
    final foreground = selected ? colors.primary : colors.onSurfaceVariant;
    final radius = BorderRadius.circular(DelfosRadius.sm);
    final hoverSurface = DelfosShellColors.navHoverSurface(theme.brightness);

    final bgColor = selected
        ? DelfosShellColors.navSelectedSurface(theme.brightness)
        : _hovered
            ? hoverSurface
            : Colors.transparent;

    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.collapsed ? 0 : DelfosSpacing.sm,
        vertical: 9,
      ),
      child: Row(
        mainAxisAlignment: widget.collapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Icon(widget.entry.icon, size: 20, color: foreground),
          if (!widget.collapsed) ...[
            const SizedBox(width: DelfosSpacing.sm),
            Expanded(
              child: Text(
                widget.entry.label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
              ),
            ),
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Semantics(
        // The sidebar is canvas-painted; an explicit button + selected state
        // keeps the active route announced to assistive technology even when
        // the label is collapsed away.
        button: true,
        selected: selected,
        label: widget.entry.label,
        child: Tooltip(
          message: widget.collapsed ? widget.entry.label : '',
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: AnimatedContainer(
              duration: DelfosDurations.fast,
              curve: DelfosCurves.defaultCurve,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: radius,
              ),
              child: InkWell(
                borderRadius: radius,
                hoverColor: Colors.transparent,
                focusColor: hoverSurface,
                onTap: () => context.go(widget.entry.path),
                child: row,
              ),
            ),
          ),
        ),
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
