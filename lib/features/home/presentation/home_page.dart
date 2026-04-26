import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../shared/layout/delfos_page_scaffold.dart';
import '../../../shared/layout/delfos_responsive_grid.dart';
import '../../../shared/widgets/delfos_badge.dart';
import '../../../shared/widgets/delfos_button.dart';
import '../../../shared/widgets/delfos_card.dart';
import '../../../shared/widgets/delfos_states.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DelfosPageScaffold(
      title: 'Base técnica',
      description:
          'Estrutura inicial do Flutter Web pronta para evolução por módulos.',
      actions: [
        DelfosButton(
          label: 'Ver status da API',
          icon: Icons.monitor_heart_outlined,
          onPressed: () => context.go(AppRoutes.apiStatus.path),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              DelfosBadge(
                label: 'Flutter Web',
                icon: Icons.web_asset_outlined,
              ),
              DelfosBadge(
                label: 'Riverpod',
                icon: Icons.account_tree_outlined,
              ),
              DelfosBadge(
                label: 'go_router',
                icon: Icons.route_outlined,
              ),
              DelfosBadge(
                label: 'ChartRenderer',
                icon: Icons.insights_outlined,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const DelfosResponsiveGrid(
            children: [
              _FoundationCard(
                title: 'Core',
                description:
                    'Configuração, roteamento, tema, network, erros e storage.',
              ),
              _FoundationCard(
                title: 'Shared',
                description:
                    'Design system, layout responsivo e contratos de gráficos.',
              ),
              _FoundationCard(
                title: 'Features',
                description:
                    'Módulos preparados para data, domain, application e presentation.',
              ),
            ],
          ),
          const SizedBox(height: 24),
          const DelfosCard(
            title: 'Estados visuais base',
            child: SizedBox(
              height: 260,
              child: DelfosConfigurationState(
                description:
                    'As telas podem compor loading, empty, error, permission e configuração incompleta.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundationCard extends StatelessWidget {
  const _FoundationCard({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return DelfosCard(
      title: title,
      child: Text(description),
    );
  }
}
