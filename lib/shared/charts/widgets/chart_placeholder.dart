import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../widgets/delfos_states.dart';
import '../chart_config.dart';
import '../chart_data.dart';

class ChartPlaceholder extends StatelessWidget {
  const ChartPlaceholder({
    required this.config,
    required this.data,
    required this.adapterLabel,
    super.key,
  });

  final ChartConfig config;
  final ChartData data;
  final String adapterLabel;

  @override
  Widget build(BuildContext context) {
    return switch (config.state) {
      ChartRenderState.loading => const DelfosLoadingState(),
      ChartRenderState.empty => DelfosEmptyState(
          title: 'Sem dados para ${config.title}',
          description: 'A visualização não recebeu pontos normalizados.',
        ),
      ChartRenderState.error => DelfosErrorState(
          title: 'Não foi possível renderizar o gráfico',
          description: config.errorMessage,
        ),
      ChartRenderState.ready => _ReadyChartPlaceholder(
          config: config,
          data: data,
          adapterLabel: adapterLabel,
        ),
    };
  }
}

class _ReadyChartPlaceholder extends StatelessWidget {
  const _ReadyChartPlaceholder({
    required this.config,
    required this.data,
    required this.adapterLabel,
  });

  final ChartConfig config;
  final ChartData data;
  final String adapterLabel;

  @override
  Widget build(BuildContext context) {
    final pointCount = data.series.fold<int>(
      0,
      (total, series) => total + series.points.length,
    );

    return Semantics(
      label: '${config.title}. $pointCount pontos. Adapter $adapterLabel.',
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(DelfosRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DelfosSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                config.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (config.description != null) ...[
                const SizedBox(height: DelfosSpacing.xs),
                Text(config.description!),
              ],
              const Spacer(),
              Text('Tipo: ${config.type.name}'),
              Text('Séries: ${data.series.length}'),
              Text('Pontos: $pointCount'),
              Text('Adapter: $adapterLabel'),
            ],
          ),
        ),
      ),
    );
  }
}
