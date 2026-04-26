import 'package:flutter/material.dart';

import '../../widgets/delfos_card.dart';
import '../chart_config.dart';
import '../chart_data.dart';
import '../chart_renderer.dart';

class DelfosChartCard extends StatelessWidget {
  const DelfosChartCard({
    required this.config,
    required this.data,
    required this.renderer,
    super.key,
  });

  final ChartConfig config;
  final ChartData data;
  final ChartRenderer renderer;

  @override
  Widget build(BuildContext context) {
    return DelfosCard(
      title: config.title,
      child: SizedBox(
        height: 280,
        child: renderer.render(config: config, data: data),
      ),
    );
  }
}
