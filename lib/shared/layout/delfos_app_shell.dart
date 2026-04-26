import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_sidebar.dart';
import 'delfos_topbar.dart';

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

        if (isCompact) {
          return Scaffold(
            key: _scaffoldKey,
            appBar: DelfosTopbar(
              showMenuButton: true,
              onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            drawer: Drawer(
              child: DelfosSidebar(
                collapsed: false,
                onToggle: () => Navigator.of(context).pop(),
              ),
            ),
            body: widget.child,
          );
        }

        return Scaffold(
          appBar: DelfosTopbar(onMenuPressed: () {}),
          body: Row(
            children: [
              DelfosSidebar(
                collapsed: _sidebarCollapsed,
                onToggle: () {
                  setState(() {
                    _sidebarCollapsed = !_sidebarCollapsed;
                  });
                },
              ),
              Expanded(child: widget.child),
            ],
          ),
        );
      },
    );
  }
}
