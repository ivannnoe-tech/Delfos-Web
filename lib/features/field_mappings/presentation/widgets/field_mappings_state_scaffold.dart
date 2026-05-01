import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';

class FieldMappingsStateScaffold extends StatelessWidget {
  const FieldMappingsStateScaffold({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CatalogPageScaffold(
      title: 'De-Para de Campos',
      description:
          'Gerencie mapeamentos declarativos entre origem e campos logicos.',
      totalLabel: 'mapeamentos',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}
