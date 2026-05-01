import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';

class CredentialsStateScaffold extends StatelessWidget {
  const CredentialsStateScaffold({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CatalogPageScaffold(
      title: 'Credenciais',
      description:
          'Gerencie referencias protegidas usadas por fontes declarativas.',
      totalLabel: 'credenciais',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}
