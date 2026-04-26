import 'package:flutter/widgets.dart';

import 'chart_config.dart';
import 'chart_data.dart';

abstract interface class ChartRenderer {
  Widget render({
    required ChartConfig config,
    required ChartData data,
  });
}
