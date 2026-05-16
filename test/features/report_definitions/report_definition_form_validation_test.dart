import 'package:delfos_web/features/report_definitions/presentation/widgets/report_definition_form_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('requiredReportDefinitionText', () {
    test('rejects empty input', () {
      expect(requiredReportDefinitionText(''), isNotNull);
      expect(requiredReportDefinitionText('   '), isNotNull);
      expect(requiredReportDefinitionText(null), isNotNull);
    });

    test('rejects values that look sensitive', () {
      expect(requiredReportDefinitionText('client_secret'), isNotNull);
      expect(requiredReportDefinitionText('my apiKey value'), isNotNull);
    });

    test('accepts a plain declarative value', () {
      expect(requiredReportDefinitionText('Relatorio de vendas'), isNull);
    });
  });

  group('optionalReportDefinitionSafeText', () {
    test('accepts empty input as valid', () {
      expect(optionalReportDefinitionSafeText(''), isNull);
      expect(optionalReportDefinitionSafeText(null), isNull);
    });

    test('rejects sensitive-looking text', () {
      expect(optionalReportDefinitionSafeText('token=abc'), isNotNull);
    });
  });

  group('validReportDefinitionStableKey', () {
    test('rejects empty and sensitive keys', () {
      expect(validReportDefinitionStableKey(''), isNotNull);
      expect(validReportDefinitionStableKey('api_key'), isNotNull);
    });

    test('rejects keys with invalid characters', () {
      expect(validReportDefinitionStableKey('Sales Report'), isNotNull);
      expect(validReportDefinitionStableKey('UPPER'), isNotNull);
      expect(validReportDefinitionStableKey('bad..key'), isNotNull);
    });

    test('rejects keys longer than 80 characters', () {
      expect(
        validReportDefinitionStableKey('a' * 81),
        isNotNull,
      );
    });

    test('accepts a normalized stable key', () {
      expect(validReportDefinitionStableKey('sales_report-2026'), isNull);
    });
  });

  group('validReportDefinitionOptionalColumns', () {
    test('accepts empty input', () {
      expect(validReportDefinitionOptionalColumns(''), isNull);
    });

    test('rejects values outside the 1..24 range or non-numeric', () {
      expect(validReportDefinitionOptionalColumns('0'), isNotNull);
      expect(validReportDefinitionOptionalColumns('25'), isNotNull);
      expect(validReportDefinitionOptionalColumns('abc'), isNotNull);
    });

    test('accepts a value within range', () {
      expect(validReportDefinitionOptionalColumns('12'), isNull);
    });
  });

  group('validReportDefinitionTags', () {
    test('rejects sensitive tags', () {
      expect(validReportDefinitionTags('sales, client_secret'), isNotNull);
    });

    test('rejects tags with invalid characters', () {
      expect(validReportDefinitionTags('Sales Tag'), isNotNull);
    });

    test('accepts a comma separated list of normalized tags', () {
      expect(validReportDefinitionTags('sales, finance, q1-2026'), isNull);
    });
  });

  group('JSON validators', () {
    test('validReportDefinitionJsonArray accepts empty and valid arrays', () {
      expect(validReportDefinitionJsonArray(''), isNull);
      expect(validReportDefinitionJsonArray('[{"key":"a"}]'), isNull);
    });

    test('validReportDefinitionJsonArray rejects malformed/non-array json', () {
      expect(validReportDefinitionJsonArray('{not json'), isNotNull);
      expect(validReportDefinitionJsonArray('{"key":"a"}'), isNotNull);
    });

    test('validReportDefinitionJsonObject accepts empty and valid objects', () {
      expect(validReportDefinitionJsonObject(''), isNull);
      expect(validReportDefinitionJsonObject('{"domain":"sales"}'), isNull);
    });

    test('validReportDefinitionJsonObject rejects malformed/non-object json',
        () {
      expect(validReportDefinitionJsonObject('[1,2]'), isNotNull);
      expect(validReportDefinitionJsonObject('broken'), isNotNull);
    });
  });

  group('ReportDefinitionFormResult', () {
    test('toDraft carries the tenant boundary and references', () {
      const result = ReportDefinitionFormResult(
        reportKey: 'sales_report',
        name: 'Relatorio de vendas',
        status: 'active',
        visibility: 'tenant',
        queryDefinitionId: 'query-1',
        dashboardDefinitionId: 'dashboard-1',
        layout: {'type': 'paged'},
        sections: [],
        blocks: [],
        filters: [],
        parameters: [],
        exportOptions: {},
        tags: ['sales'],
        metadata: {},
        settings: {},
      );

      final draft = result.toDraft('tenant-1');

      expect(draft.tenantId, 'tenant-1');
      expect(draft.reportKey, 'sales_report');
      expect(draft.queryDefinitionId, 'query-1');
      expect(draft.dashboardDefinitionId, 'dashboard-1');

      final update = result.toUpdate();
      expect(update.name, 'Relatorio de vendas');
      expect(update.visibility, 'tenant');
    });
  });
}
