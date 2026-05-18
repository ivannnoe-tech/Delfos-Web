import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_dimension_form_state.dart';

void main() {
  test('round-trips through fromMap / toPayload', () {
    final state = DimensionFormState.fromMap(const {
      'key': 'cidade',
      'name': 'Cidade',
      'semanticType': 'city',
      'domain': 'geography',
      'datasetKey': 'customers_demo',
      'cardinalityHint': 'medium',
      'status': 'review',
      'tags': ['geografia'],
    });
    final payload = state.toPayload();
    expect(payload['key'], 'cidade');
    expect(payload['domain'], 'geography');
    expect(payload['cardinalityHint'], 'medium');
    state.dispose();
  });

  test('empty() defaults domain to first and cardinality to unknown', () {
    final state = DimensionFormState.empty();
    final payload = state.toPayload();
    expect(payload['domain'], 'time');
    expect(payload['cardinalityHint'], 'unknown');
    expect(payload['status'], 'draft');
    state.dispose();
  });
}
