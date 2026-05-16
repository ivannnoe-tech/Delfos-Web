import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Top bar of the application shell.
///
/// Canonical visual reference (`docs/visual-reference/delfos-app.html`): the
/// top bar sits over the content column only — the sidebar runs full height
/// beside it. The shell scopes it as the inner [Scaffold]'s app bar, so it is
/// a real [AppBar] (header semantics, surface + bottom border via the theme).
/// The brand lives in the sidebar header; the top bar carries contextual
/// actions only.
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
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: height,
      leading: showMenuButton
          ? IconButton(
              tooltip: 'Abrir navegação',
              icon: const Icon(Icons.menu),
              onPressed: onMenuPressed,
            )
          : null,
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: DelfosSpacing.lg),
          child: _EnvironmentBadge(),
        ),
      ],
    );
  }
}

class _EnvironmentBadge extends StatelessWidget {
  const _EnvironmentBadge();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Ambiente local',
      child: Chip(
        label: const Text('Local'),
        visualDensity: VisualDensity.compact,
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}
