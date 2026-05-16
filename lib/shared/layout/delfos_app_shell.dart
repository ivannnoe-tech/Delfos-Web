import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_sidebar.dart';
import 'delfos_topbar.dart';

/// Application shell.
///
/// Matches the canonical visual reference shell grid
/// (`docs/visual-reference/delfos-app.html`): the sidebar runs full height on
/// the left and the top bar sits over the content area only. The content area
/// is an inner [Scaffold] so the top bar is a real, scoped app bar. On compact
/// layouts the sidebar collapses into a drawer.
class DelfosAppShell extends StatefulWidget {
  const DelfosAppShell({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<DelfosAppShell> createState() => _DelfosAppShellState();
}

class _DelfosAppShellState extends State<DelfosAppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _sidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < DelfosBreakpoints.tablet;

        // Content area: the top bar is scoped here as the inner Scaffold's
        // app bar, so the sidebar can run full height beside it.
        final contentArea = Scaffold(
          appBar: DelfosTopbar(
            showMenuButton: isCompact,
            onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          body: widget.child,
        );

        if (isCompact) {
          return Scaffold(
            key: _scaffoldKey,
            drawer: Drawer(
              child: DelfosSidebar(
                collapsed: false,
                onToggle: () => Navigator.of(context).pop(),
              ),
            ),
            body: contentArea,
          );
        }

        return Scaffold(
          body: Row(
            children: [
              DelfosSidebar(
                collapsed: _sidebarCollapsed,
                onToggle: () => setState(
                  () => _sidebarCollapsed = !_sidebarCollapsed,
                ),
              ),
              Expanded(child: contentArea),
            ],
          ),
        );
      },
    );
  }
}
