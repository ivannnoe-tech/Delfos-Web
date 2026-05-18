import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_glossary_term_form_state.dart';

void main() {
  test('round-trips through fromMap / toPayload', () {
    final state = GlossaryTermFormState.fromMap(const {
      'key': 'cliente_ativo',
      'name': 'Cliente ativo',
      'description': 'Termo declarativo.',
      'aliases': ['conta ativa'],
      'domain': 'customer',
      'relatedMeasureKeys': ['pedidos'],
      'relatedDimensionKeys': ['cidade'],
      'status': 'review',
      'tags': ['glossario'],
    });
    final payload = state.toPayload();
    expect(payload['key'], 'cliente_ativo');
    expect(payload['aliases'], ['conta ativa']);
    expect(payload['relatedMeasureKeys'], ['pedidos']);
    expect(payload['relatedDimensionKeys'], ['cidade']);
    state.dispose();
  });

  test('empty() omits empty related lists from payload', () {
    final state = GlossaryTermFormState.empty();
    state.keyController.text = 'faturamento';
    state.nameController.text = 'Faturamento';
    final payload = state.toPayload();
    expect(payload.containsKey('relatedMeasureKeys'), isFalse);
    expect(payload.containsKey('aliases'), isFalse);
    expect(payload['status'], 'draft');
    state.dispose();
  });
}
