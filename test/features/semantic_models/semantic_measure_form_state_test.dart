import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart';

void main() {
  test('round-trips through fromMap / toPayload', () {
    final state = MeasureFormState.fromMap(const {
      'key': 'faturamento',
      'name': 'Faturamento',
      'description': 'Soma declarativa.',
      'aggregation': 'sum',
      'semanticType': 'currency',
      'datasetKey': 'sales_orders_demo',
      'fieldKey': 'totalAmount',
      'unit': 'BRL',
      'formatHint': 'currency',
      'status': 'review',
      'owner': 'dev-actor',
      'tags': ['comercial'],
      'isReusable': true,
    });
    final payload = state.toPayload();
    expect(payload['key'], 'faturamento');
    expect(payload['aggregation'], 'sum');
    expect(payload['isReusable'], true);
    expect(payload['tags'], ['comercial']);
    state.dispose();
  });

  test('empty() seeds sane declarative defaults', () {
    final state = MeasureFormState.empty();
    final payload = state.toPayload();
    expect(payload['aggregation'], 'sum');
    expect(payload['status'], 'draft');
    expect(payload['isReusable'], false);
    state.dispose();
  });

  test('toPayload omits blank optional fields', () {
    final state = MeasureFormState.empty();
    state.keyController.text = 'pedidos';
    state.nameController.text = 'Pedidos';
    final payload = state.toPayload();
    expect(payload.containsKey('description'), isFalse);
    expect(payload.containsKey('unit'), isFalse);
    state.dispose();
  });
}
