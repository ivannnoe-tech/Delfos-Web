import 'package:delfos_web/features/report_definitions/data/dto/report_definition_dto.dart';
import 'package:delfos_web/features/report_definitions/data/mappers/report_definition_mappers.dart';
import 'package:delfos_web/features/report_definitions/presentation/widgets/report_definition_form_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps report definition response without rendering sensitive values',
      () {
    final report = ReportDefinitionDto.fromJson({
      'id': 'report-1',
      'tenantId': 'tenant-1',
      'reportKey': 'sales_report',
      'name': 'Relatorio de vendas',
      'status': 'active',
      'visibility': 'tenant',
      'queryDefinitionId': 'query-1',
      'dashboardDefinitionId': 'dashboard-1',
      'layout': {'type': 'paged', 'apiKey': 'real-secret-value'},
      'sections': [
        {'key': 'overview', 'title': 'Visao geral', 'token': 'secret'},
      ],
      'blocks': [
        {
          'key': 'summary',
          'title': 'Resumo',
          'type': 'metric',
          'options': {'clientSecret': 'secret', 'format': 'currency'},
        },
      ],
      'filters': [
        {'key': 'period', 'field': 'created_at', 'password': 'secret'},
      ],
      'parameters': [
        {'key': 'period', 'type': 'date_range', 'secret': 'secret'},
      ],
      'exportOptions': {
        'formats': ['pdf'],
        'apiKey': 'secret',
      },
      'tags': ['sales', 'token'],
      'metadata': {'domain': 'sales', 'password': 'secret'},
      'settings': {'visible': true, 'clientSecret': 'secret'},
    }).toDomain();

    expect(report.layout.containsKey('apiKey'), isFalse);
    expect(report.sections.first.containsKey('token'), isFalse);
    expect(report.blocks.first['options'], {'format': 'currency'});
    expect(report.filters.first.containsKey('password'), isFalse);
    expect(report.parameters.first.containsKey('secret'), isFalse);
    expect(report.exportOptions.containsKey('apiKey'), isFalse);
    expect(report.tags, ['sales']);
    expect(report.metadata, {'domain': 'sales'});
    expect(report.settings, {'visible': true});
  });

  test('form parsing sanitizes tags and declarative JSON payloads', () {
    final tags = safeReportDefinitionTags(['sales', 'apiKey', 'finance']);
    final metadata = parseReportDefinitionJsonObject(
      '{"domain":"sales","token":"secret"}',
    );
    final blocks = parseReportDefinitionJsonArray(
      '[{"key":"summary","options":{"password":"secret","format":"number"}}]',
    );

    expect(tags, ['sales', 'finance']);
    expect(metadata, {'domain': 'sales'});
    expect(blocks.single['options'], {'format': 'number'});
  });
}
