import 'chart_type.dart';

enum ChartRenderState {
  ready,
  loading,
  empty,
  error,
}

class ChartConfig {
  const ChartConfig({
    required this.type,
    required this.title,
    this.description,
    this.unit,
    this.periodLabel,
    this.state = ChartRenderState.ready,
    this.errorMessage,
  });

  final ChartType type;
  final String title;
  final String? description;
  final String? unit;
  final String? periodLabel;
  final ChartRenderState state;
  final String? errorMessage;
}
