import 'package:flutter/widgets.dart';

import '../chart_config.dart';
import '../chart_data.dart';
import '../chart_renderer.dart';
import '../widgets/chart_placeholder.dart';

class FlChartAdapter implements ChartRenderer {
  const FlChartAdapter();

  @override
  Widget render({
    required ChartConfig config,
    required ChartData data,
  }) {
    return ChartPlaceholder(
      config: config,
      data: data,
      adapterLabel: 'fl_chart',
    );
  }
}
