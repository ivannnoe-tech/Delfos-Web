import 'package:delfos_web/shared/widgets/catalog/catalog_filter_chips.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _options = [
  CatalogFilterOption(value: 'all', label: 'Todos'),
  CatalogFilterOption(value: 'active', label: 'Ativos', count: 3),
];

Widget _host({required String selected, required ValueChanged<String> onSel}) {
  return MaterialApp(
    home: Scaffold(
      body: CatalogFilterChips(
        label: 'Status',
        selectedValue: selected,
        options: _options,
        onSelected: onSel,
      ),
    ),
  );
}

void main() {
  testWidgets('renders the group label and every option', (tester) async {
    await tester.pumpWidget(_host(selected: 'all', onSel: (_) {}));

    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('Ativos 3'), findsOneWidget);
  });

  testWidgets('reports the chosen value through onSelected', (tester) async {
    String? chosen;
    await tester.pumpWidget(
      _host(selected: 'all', onSel: (value) => chosen = value),
    );

    await tester.tap(find.text('Ativos 3'));
    expect(chosen, 'active');
  });

  testWidgets('marks the active option as selected', (tester) async {
    await tester.pumpWidget(_host(selected: 'active', onSel: (_) {}));

    final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
    final active = chips.firstWhere((chip) => chip.selected);
    expect((active.label as Text).data, 'Ativos 3');
  });
}
