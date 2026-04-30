import 'package:flutter/material.dart';

import '../../../../core/error/app_error.dart';
import '../../../../shared/widgets/delfos_states.dart';

class CatalogErrorView extends StatelessWidget {
  const CatalogErrorView({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError ? error as AppError : null;
    final details = appError?.details.join('\n');

    return DelfosErrorState(
      title: 'Não foi possível carregar o catálogo',
      description: [
        appError?.message ?? 'A API retornou uma falha inesperada.',
        if (details != null && details.isNotEmpty) details,
      ].join('\n'),
      requestId: appError?.requestId,
      correlationId: appError?.correlationId,
      onRetry: onRetry,
    );
  }
}
