import 'package:delfos_web/shared/charts/charts.dart';
import 'package:delfos_web/shared/widgets/delfos_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _series = ChartData(
  series: [
    ChartSeries(
      name: 'Receita',
      points: [
        ChartDataPoint(category: 'Jan', value: 10),
        ChartDataPoint(category: 'Fev', value: 20),
      ],
    ),
  ],
  categories: ['Jan', 'Fev'],
);

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  test('ChartData.isEmpty reflects whether any series has points', () {
    expect(_series.isEmpty, isFalse);
    expect(
      const ChartData(series: [ChartSeries(name: 's', points: [])]).isEmpty,
      isTrue,
    );
  });

  testWidgets('adapter renders a ready chart with type and point counts',
      (tester) async {
    const renderer = FlChartAdapter();

    await tester.pumpWidget(
      _host(
        renderer.render(
          config: const ChartConfig(type: ChartType.bar, title: 'Receita'),
          data: _series,
        ),
      ),
    );

    expect(find.text('Receita'), findsWidgets);
    expect(find.text('Tipo: bar'), findsOneWidget);
    expect(find.text('Pontos: 2'), findsOneWidget);
    expect(find.text('Adapter: fl_chart'), findsOneWidget);
  });

  testWidgets('adapter maps loading state to the canonical loading widget',
      (tester) async {
    const renderer = FlChartAdapter();

    await tester.pumpWidget(
      _host(
        renderer.render(
          config: const ChartConfig(
            type: ChartType.line,
            title: 'Receita',
            state: ChartRenderState.loading,
          ),
          data: _series,
        ),
      ),
    );

    expect(find.byType(DelfosLoadingState), findsOneWidget);
  });

  testWidgets('adapter maps empty state to the canonical empty widget',
      (tester) async {
    const renderer = FlChartAdapter();

    await tester.pumpWidget(
      _host(
        renderer.render(
          config: const ChartConfig(
            type: ChartType.pie,
            title: 'Receita',
            state: ChartRenderState.empty,
          ),
          data: const ChartData(series: []),
        ),
      ),
    );

    expect(find.byType(DelfosEmptyState), findsOneWidget);
    expect(find.textContaining('Sem dados para Receita'), findsOneWidget);
  });

  testWidgets('adapter maps error state to the canonical error widget',
      (tester) async {
    const renderer = FlChartAdapter();

    await tester.pumpWidget(
      _host(
        renderer.render(
          config: const ChartConfig(
            type: ChartType.area,
            title: 'Receita',
            state: ChartRenderState.error,
            errorMessage: 'Pontos não normalizados.',
          ),
          data: const ChartData(series: []),
        ),
      ),
    );

    expect(find.byType(DelfosErrorState), findsOneWidget);
    expect(find.textContaining('Pontos não normalizados.'), findsOneWidget);
  });

  testWidgets('DelfosChartCard renders through the injected renderer contract',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosChartCard(
          config: ChartConfig(type: ChartType.bar, title: 'Vendas por mês'),
          data: _series,
          renderer: FlChartAdapter(),
        ),
      ),
    );

    expect(find.text('Vendas por mês'), findsWidgets);
    expect(find.text('Tipo: bar'), findsOneWidget);
  });
}
