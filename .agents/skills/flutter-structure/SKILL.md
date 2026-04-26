---
name: delfos-web-flutter-structure
description: Use ao criar ou reorganizar a estrutura Flutter Web do delfos-web, incluindo pastas core/shared/features, Riverpod, go_router, tema, network, bootstrap e testes base.
---

# Skill — Estrutura Flutter Web do delfos-web

Use esta skill quando a tarefa envolver criação, reorganização ou revisão da base técnica do `delfos-web`.

## Leitura obrigatória antes de agir

- `AGENTS.md`
- `DESIGN.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`
- `docs/chart-renderer.md`

## Objetivo

Criar uma base Flutter Web limpa, modular, responsiva, testável e preparada para dashboards white label.

## Stack esperada

- Flutter stable, versão mínima 3.41
- Dart 3.5+
- Riverpod
- go_router
- dio
- freezed
- json_serializable
- flutter_secure_storage
- intl
- fl_chart e graphic somente atrás do ChartRenderer

## Estrutura base recomendada

```text
lib/
├── main.dart
├── bootstrap.dart
├── app.dart
├── core/
│   ├── config/
│   ├── router/
│   ├── theme/
│   ├── network/
│   ├── error/
│   ├── storage/
│   └── i18n/
├── shared/
│   ├── widgets/
│   ├── charts/
│   ├── layout/
│   └── extensions/
└── features/
    ├── auth/
    ├── tenants/
    ├── users/
    ├── permissions/
    ├── connections/
    ├── datasets/
    ├── field_mappings/
    ├── dashboards/
    ├── reports/
    ├── white_label/
    └── preferences/
```

## Regras de implementação

- Features seguem `data → domain → application → presentation`.
- Widgets não fazem chamada HTTP direta.
- Providers/controllers orquestram estado.
- DTOs ficam na camada `data`.
- Entidades ficam na camada `domain`.
- Componentes compartilhados ficam em `shared/widgets`.
- Layouts compartilhados ficam em `shared/layout`.
- Tema e tokens ficam em `core/theme`.
- Rotas ficam em `core/router`.
- Network fica em `core/network`.
- Não usar `Navigator.push` direto em features.
- Não criar componente visual comum dentro de feature.

## Checklist de saída

- `flutter analyze` previsto/rodando sem warnings.
- `flutter test` previsto/rodando.
- tema claro e escuro respeitados.
- rotas centralizadas.
- nenhum import direto de biblioteca de gráfico em features.
- nenhum hardcode de cor em tela de feature.
- documentação atualizada quando a estrutura mudar.
