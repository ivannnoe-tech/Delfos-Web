import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_nested_key_validator.dart';

void main() {
  group('stableKeyError', () {
    test('accepts a valid lower snake key', () {
      expect(stableKeyError('faturamento'), isNull);
      expect(stableKeyError('ticket_medio'), isNull);
      expect(stableKeyError('cidade-1'), isNull);
    });

    test('rejects empty, uppercase and bad chars', () {
      expect(stableKeyError(''), isNotNull);
      expect(stableKeyError('Faturamento'), isNotNull);
      expect(stableKeyError('faturamento '), isNotNull);
      expect(stableKeyError('_x'), isNotNull);
    });
  });

  group('duplicateKeys', () {
    test('returns the set of duplicated keys', () {
      expect(duplicateKeys(['a', 'b', 'a', 'c', 'c']), {'a', 'c'});
      expect(duplicateKeys(['a', 'b']), isEmpty);
    });
  });

  group('measureWarnings', () {
    test('flags missing key, name and aggregation', () {
      final w = measureWarnings(
        key: '',
        name: '',
        aggregation: '',
        semanticType: 'unknown',
        datasetKey: '',
      );
      expect(w, contains('Key obrigatória.'));
      expect(w, contains('Nome obrigatório.'));
      expect(w, contains('Agregação obrigatória.'));
      expect(w, contains('Semantic type "unknown" — refine se possível.'));
      expect(w, contains('Dataset não associado.'));
    });

    test('clean measure has no warnings', () {
      final w = measureWarnings(
        key: 'faturamento',
        name: 'Faturamento',
        aggregation: 'sum',
        semanticType: 'currency',
        datasetKey: 'sales_orders_demo',
      );
      expect(w, isEmpty);
    });
  });
}
