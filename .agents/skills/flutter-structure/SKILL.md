---
name: delfos-web-flutter-structure
description: "Crie ou reorganize estrutura Flutter Web do delfos-web: core, shared, features, Riverpod, go_router, tema, network e testes."
---

# Skill — Estrutura Flutter Web do delfos-web

Use esta skill quando a tarefa envolver criação, reorganização ou revisão da base técnica do `delfos-web`.

## Quando não usar

Não use para revisar contrato de API isolado, corrigir CI ou desenhar componente específico sem impacto estrutural. Para mudanças grandes, use também `delfos-web-execution-plan`.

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

## Fluxo obrigatório

1. Conferir padrão existente antes de criar pasta/arquivo novo.
2. Separar `core`, `shared` e `features`.
3. Garantir feature em `data → domain → application → presentation`.
4. Centralizar rotas em `core/router`.
5. Centralizar network em `core/network`.
6. Centralizar tokens e tema em `core/theme`.
7. Prever testes e estados visuais obrigatórios.

## Regras de implementação

- Widgets não fazem chamada HTTP direta.
- Providers/controllers orquestram estado.
- DTOs ficam na camada `data`.
- Entidades ficam na camada `domain`.
- Componentes compartilhados ficam em `shared/widgets`.
- Layouts compartilhados ficam em `shared/layout`.
- Não usar `Navigator.push` direto em features.
- Não criar componente visual comum dentro de feature.

## Checklist de saída

- `flutter analyze` previsto/executado quando existir.
- `flutter test` previsto/executado quando existir.
- Tema claro e escuro respeitados.
- Rotas centralizadas.
- Nenhum import direto de biblioteca de gráfico em features.
- Nenhum hardcode de cor em tela de feature.
- Documentação atualizada quando a estrutura mudar.

## Saída esperada

- estrutura criada/alterada;
- decisões técnicas tomadas;
- comandos executados ou pendentes;
- riscos conhecidos;
- documentação atualizada.
