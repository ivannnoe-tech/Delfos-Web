import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/theme_mode_provider.dart';
import '../../core/theme/tokens.dart';

/// Top bar of the application shell.
///
/// Mirrors the canonical visual reference (`Base Visual/delfos-app.html`
/// `.topbar`): breadcrumbs on the left, then a visual search box, the
/// environment/tenant pill and a contextual action. It is a real [AppBar]
/// (header semantics, surface + bottom border via the theme), scoped by the
/// shell as the inner [Scaffold]'s app bar.
class DelfosTopbar extends StatelessWidget implements PreferredSizeWidget {
  const DelfosTopbar({
    required this.onMenuPressed,
    this.showMenuButton = false,
    super.key,
  });

  /// Opens the navigation drawer on compact layouts.
  final VoidCallback onMenuPressed;

  /// Whether to render the drawer toggle (compact layout only).
  final bool showMenuButton;

  /// Canonical shell top bar height (`--topbar-h`).
  static const double height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final compact = showMenuButton;

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: height,
      titleSpacing: compact ? 0 : DelfosSpacing.lg,
      leading: compact
          ? IconButton(
              tooltip: 'Abrir navegação',
              icon: const Icon(Icons.menu),
              onPressed: onMenuPressed,
            )
          : null,
      title: compact ? null : const _Breadcrumbs(),
      actions: [
        if (!compact) ...[
          const _TopbarSearch(),
          const SizedBox(width: DelfosSpacing.sm),
        ],
        const _TenantPill(),
        const SizedBox(width: DelfosSpacing.xs),
        const _ThemeToggle(),
        const SizedBox(width: DelfosSpacing.xxs),
        const _NotificationBell(),
        const SizedBox(width: DelfosSpacing.lg),
      ],
    );
  }
}

/// `Workspace › <seção atual>` — derived from the active route.
class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs();

  /// Route path → human label, matching the sidebar navigation.
  static const _sectionLabels = <String, String>{
    '/': 'Início',
    '/status/api': 'Status da API',
    '/catalog/connections': 'Fontes',
    '/catalog/credentials': 'Credenciais',
    '/catalog/field-mappings': 'De-Para',
    '/catalog/datasets': 'Datasets',
    '/catalog/query-definitions': 'Queries',
    '/catalog/dashboard-definitions': 'Dashboards',
    '/catalog/report-definitions': 'Relatórios',
    '/runtime/execution-requests': 'Execuções',
  };

  String? _sectionFor(String path) {
    if (_sectionLabels.containsKey(path)) {
      return _sectionLabels[path];
    }
    for (final entry in _sectionLabels.entries) {
      if (entry.key != '/' && path.startsWith(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final section = _sectionFor(GoRouterState.of(context).uri.path);
    final crumbStyle = Theme.of(context).textTheme.bodyMedium;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Workspace',
          style: crumbStyle?.copyWith(color: colors.onSurfaceVariant),
        ),
        if (section != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.xs),
            child: Icon(
              Icons.chevron_right,
              size: 16,
              color: colors.outline,
            ),
          ),
          Flexible(
            child: Text(
              section,
              overflow: TextOverflow.ellipsis,
              style: crumbStyle?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Visual-only search box (`.search`) — foundation-safe: it sets the premium
/// shape of the reference top bar without wiring real search behaviour yet.
class _TopbarSearch extends StatelessWidget {
  const _TopbarSearch();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label: 'Busca da plataforma (visual)',
      child: Container(
        width: 280,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.sm),
        decoration: BoxDecoration(
          color: DelfosShellColors.mutedSurface(theme.brightness),
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: 18, color: colors.onSurfaceVariant),
            const SizedBox(width: DelfosSpacing.xs),
            Expanded(
              child: Text(
                'Buscar na plataforma…',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Text(
                '⌘K',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Environment/tenant pill (`.tenant-pill`). Foundation-safe: it shows the
/// local environment and remains the stable semantics anchor for the shell.
class _TenantPill extends StatelessWidget {
  const _TenantPill();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label: 'Ambiente local',
      child: Container(
        height: 32,
        padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
        decoration: BoxDecoration(
          color: DelfosShellColors.mutedSurface(theme.brightness),
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'L',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: DelfosSpacing.xs),
            Text(
              'Local',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: DelfosSpacing.xxs),
            Icon(Icons.unfold_more, size: 16, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Light/dark theme toggle. Switches [themeModeProvider] between light and
/// dark; the icon reflects the action, not the current state.
class _ThemeToggle extends ConsumerWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: isDark ? 'Mudar para tema claro' : 'Mudar para tema escuro',
      visualDensity: VisualDensity.compact,
      icon: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        size: 20,
        color: colors.onSurfaceVariant,
      ),
      onPressed: () => ref.read(themeModeProvider.notifier).state =
          isDark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}

/// Decorative notification action (`.icon-btn` with `.dot`). Foundation-safe:
/// it carries no real notification logic yet.
class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Notificações (visual)',
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.notifications_outlined,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
