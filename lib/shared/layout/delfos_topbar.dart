import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/tokens.dart';

class DelfosTopbar extends StatelessWidget implements PreferredSizeWidget {
  const DelfosTopbar({
    required this.onMenuPressed,
    this.showMenuButton = false,
    super.key,
  });

  final VoidCallback onMenuPressed;
  final bool showMenuButton;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: showMenuButton
          ? IconButton(
              tooltip: 'Abrir navegação',
              icon: const Icon(Icons.menu),
              onPressed: onMenuPressed,
            )
          : null,
      titleSpacing: showMenuButton ? 0 : DelfosSpacing.lg,
      title: Text(
        AppConfig.appName,
        overflow: TextOverflow.ellipsis,
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: DelfosSpacing.md),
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
