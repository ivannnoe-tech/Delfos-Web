import 'package:flutter/material.dart';

import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/connection.dart';

List<CatalogStat> buildConnectionStats(List<Connection> items) {
  return [
    CatalogStat(
      label: 'Ativas',
      value: items.where((item) => item.status == 'active').length.toString(),
      description: 'status active',
      icon: Icons.check_circle_outline,
      tone: CatalogBadgeTone.success,
    ),
    CatalogStat(
      label: 'Draft',
      value: items.where((item) => item.status == 'draft').length.toString(),
      description: 'configuracao declarativa',
      icon: Icons.edit_note_outlined,
      tone: CatalogBadgeTone.warning,
    ),
    CatalogStat(
      label: 'Com credentialRef',
      value:
          items.where((item) => item.hasCredentialReference).length.toString(),
      description: 'referencia segura',
      icon: Icons.key_outlined,
      tone: CatalogBadgeTone.info,
    ),
    CatalogStat(
      label: 'Customer API',
      value:
          items.where((item) => item.type == 'customer_api').length.toString(),
      description: 'tipo declarativo',
      icon: Icons.hub_outlined,
      tone: CatalogBadgeTone.primary,
    ),
  ];
}
