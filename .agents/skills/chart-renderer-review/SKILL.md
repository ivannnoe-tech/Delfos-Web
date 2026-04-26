---
name: delfos-web-chart-renderer-review
description: "Revise ChartRenderer Flutter: modelos de chart, adapters fl_chart/graphic, KPI cards, tooltips, responsividade e fallback textual."
---

# Skill — ChartRenderer do Delfos Web

Use esta skill quando a tarefa envolver gráficos, KPIs, dashboards, ranking, tabelas analíticas, cards de gráfico, adapters `fl_chart`/`graphic` ou normalização de dados para visualização.

## Quando não usar

Não use para componente visual comum sem gráfico. Para botão, card, modal, toolbar ou layout geral, use `delfos-web-design-system-review`.

## Leitura obrigatória antes de agir

- `AGENTS.md`
- `docs/chart-renderer.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`

## Objetivo

Impedir acoplamento das features a bibliotecas concretas de gráfico e garantir consistência visual/funcional nos dashboards.

## Regra principal

É proibido importar diretamente em `features/`:

```dart
package:fl_chart/...
package:graphic/...
```

Somente adapters internos em `lib/shared/charts/adapters/` podem importar essas libs.

## Estrutura esperada

```text
lib/shared/charts/
├── chart_renderer.dart
├── chart_config.dart
├── chart_data.dart
├── chart_type.dart
├── adapters/
│   ├── fl_chart_adapter.dart
│   └── graphic_adapter.dart
└── widgets/
    └── delfos_chart_card.dart
```

## Fluxo obrigatório

1. Definir contrato declarativo do gráfico antes do adapter concreto.
2. Garantir que a feature entregue dados normalizados.
3. Escolher adapter apenas dentro de `shared/charts/adapters/`.
4. Modelar loading, empty, error e fallback textual.
5. Validar tema claro/escuro e responsividade.
6. Evitar depender apenas de cor para transmitir informação.

## Tipos iniciais

- KPI card
- line
- bar
- horizontal bar
- pie/donut com uso moderado
- area
- table chart
- ranking

## Regras de dados

- Features entregam dados normalizados.
- Renderer não deve conhecer payload bruto da API.
- Configuração do gráfico deve ser declarativa.
- Unidade, série, categoria e período devem ser explícitos.
- Loading, empty e error são estados do gráfico, não improvisos visuais.

## Checklist

- A feature não importou lib de gráfico diretamente?
- O renderer aceita configuração agnóstica?
- Há fallback textual/tabela quando necessário?
- Tooltips são legíveis?
- O gráfico funciona em claro e escuro?
- O gráfico é responsivo?
- A legenda não quebra em telas menores?
- O gráfico não depende apenas de cor?

## Saída esperada

- tipos/configurações de gráficos alterados;
- adapters afetados;
- estados visuais contemplados;
- validação responsiva;
- riscos de acoplamento encontrados.
