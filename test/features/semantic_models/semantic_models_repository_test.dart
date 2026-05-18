import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/data/repositories/semantic_models_repository.dart';
import 'package:delfos_web/features/semantic_models/domain/semantic_model.dart';

void main() {
  test('draft payload carries measures/dimensions/glossaryTerms', () {
    final draft = SemanticModelDraft(
      tenantId: 'tenant-1',
      modelKey: 'commercial_demo',
      name: 'Comercial Demo',
      status: 'draft',
      datasetKeys: const ['sales_orders_demo'],
      tags: const [],
      measures: const [
        {'key': 'faturamento', 'name': 'Faturamento', 'aggregation': 'sum'},
      ],
      dimensions: const [
        {'key': 'cidade', 'name': 'Cidade', 'domain': 'geography'},
      ],
      glossaryTerms: const [
        {'key': 'cliente_ativo', 'name': 'Cliente ativo', 'domain': 'customer'},
      ],
    );
    final payload = debugSemanticModelDraftPayload(draft);
    expect((payload['measures'] as List), hasLength(1));
    expect((payload['dimensions'] as List), hasLength(1));
    expect((payload['glossaryTerms'] as List), hasLength(1));
  });

  test(
    'update payload retains empty measures list so API can clear stale items',
    () {
      final update = const SemanticModelUpdate(
        name: 'Updated Name',
        measures: [],
      );
      final payload = debugSemanticModelUpdatePayload(update);
      expect(payload.containsKey('measures'), isTrue);
      expect(payload['measures'], isEmpty);
    },
  );

  test(
    'update payload omits nested arrays when null (not edited)',
    () {
      final update = const SemanticModelUpdate(name: 'Updated Name');
      final payload = debugSemanticModelUpdatePayload(update);
      expect(payload.containsKey('measures'), isFalse);
      expect(payload.containsKey('dimensions'), isFalse);
      expect(payload.containsKey('glossaryTerms'), isFalse);
      expect(payload.containsKey('quality'), isFalse);
    },
  );
}
