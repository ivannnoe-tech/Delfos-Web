import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/domain/semantic_model.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_detail_panel.dart';

SemanticModel _model({List<Map<String, Object?>> measures = const []}) {
  return SemanticModel(
    id: 'id-1',
    tenantId: 'tenant-1',
    modelKey: 'commercial_demo',
    name: 'Comercial Demo',
    description: null,
    status: 'review',
    datasetKeys: const [],
    owner: null,
    steward: null,
    certificationOwner: null,
    tags: const [],
    measures: measures,
    dimensions: const [],
    glossaryTerms: const [],
    quality: const {},
    metadata: const {},
    settings: const {},
    createdAt: null,
    updatedAt: null,
  );
}

void main() {
  testWidgets('renders per-section empty states when no nested items',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticModelDetailPanel(model: _model()),
          ),
        ),
      ),
    );
    expect(find.text('Nenhuma métrica definida.'), findsOneWidget);
    expect(find.text('Nenhuma dimensão definida.'), findsOneWidget);
    expect(find.text('Nenhum termo de glossário definido.'), findsOneWidget);
  });

  testWidgets('renders a measure card when measures exist', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticModelDetailPanel(
              model: _model(
                measures: const [
                  {
                    'key': 'faturamento',
                    'name': 'Faturamento',
                    'aggregation': 'sum',
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Faturamento'), findsWidgets);
  });
}
