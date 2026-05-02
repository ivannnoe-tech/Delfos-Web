import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';

class ExecutionRequestsStateScaffold extends StatelessWidget {
  const ExecutionRequestsStateScaffold({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CatalogPageScaffold(
      title: 'Execuções',
      description:
          'Runtime Monitor Foundation para solicitações declarativas de execução futura.',
      totalLabel: 'solicitações',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}
