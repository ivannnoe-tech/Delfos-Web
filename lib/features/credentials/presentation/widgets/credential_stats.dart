import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/credential.dart';

List<CatalogStat> buildCredentialStats(List<Credential> credentials) {
  final active = credentials.where((item) => item.status == 'active').length;
  final revoked = credentials.where((item) => item.status == 'revoked').length;
  final withMaskedPreview =
      credentials.where((item) => item.maskedPreview != null).length;

  return [
    CatalogStat(
      label: 'Ativas',
      value: active.toString(),
      tone: CatalogBadgeTone.success,
    ),
    CatalogStat(
      label: 'Revogadas',
      value: revoked.toString(),
      tone: CatalogBadgeTone.danger,
    ),
    CatalogStat(
      label: 'Com preview',
      value: withMaskedPreview.toString(),
      tone: CatalogBadgeTone.info,
    ),
  ];
}
