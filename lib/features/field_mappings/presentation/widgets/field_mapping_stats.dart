import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/field_mapping.dart';

List<CatalogStat> buildFieldMappingStats(List<FieldMapping> mappings) {
  final active = mappings.where((item) => item.status == 'active').length;
  final inactive = mappings.where((item) => item.status == 'inactive').length;
  final required = mappings.where((item) => item.required).length;

  return [
    CatalogStat(
      label: 'Ativos',
      value: active.toString(),
      tone: CatalogBadgeTone.success,
    ),
    CatalogStat(
      label: 'Inativos',
      value: inactive.toString(),
      tone: CatalogBadgeTone.neutral,
    ),
    CatalogStat(
      label: 'Obrigatorios',
      value: required.toString(),
      tone: CatalogBadgeTone.info,
    ),
  ];
}
