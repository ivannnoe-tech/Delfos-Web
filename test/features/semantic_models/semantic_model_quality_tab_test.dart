import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_quality_tab.dart';

void main() {
  testWidgets('summarises counts and surfaces aggregated warnings',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SemanticModelQualityTab(
            measureCount: 3,
            dimensionCount: 2,
            glossaryCount: 4,
            warnings: ['Key obrigatória.'],
          ),
        ),
      ),
    );

    expect(find.textContaining('3'), findsWidgets);
    expect(find.textContaining('Key obrigatória.'), findsOneWidget);
  });
}
