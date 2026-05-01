import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';

class ConnectionsStateScaffold extends StatelessWidget {
  const ConnectionsStateScaffold({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CatalogPageScaffold(
      title: 'Fontes de Dados',
      description:
          'Gerencie conexoes declarativas usadas por datasets e mapeamentos.',
      totalLabel: 'fontes',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}
