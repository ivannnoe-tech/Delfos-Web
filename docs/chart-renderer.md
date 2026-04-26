# ChartRenderer — Delfos Web

> Status: documento normativo  
> Escopo: abstração para gráficos no Flutter Web.

---

## 1. Objetivo

Evitar acoplamento das features a bibliotecas concretas de gráfico.

Features usam `ChartRenderer`. Adapters internos usam `fl_chart` ou `graphic`.

---

## 2. Regra principal

É proibido importar diretamente em `features/`:

```dart
package:fl_chart/...
package:graphic/...
```

Somente adapters em `lib/shared/charts/adapters/` podem importar essas bibliotecas.

---

## 3. Estrutura sugerida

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

---

## 4. Tipos iniciais

- KPI card
- line
- bar
- horizontal bar
- pie/donut, com uso moderado
- area
- table chart
- ranking

---

## 5. Configuração mínima

Todo gráfico deve receber:

- tipo
- título
- dados normalizados
- série
- eixo/unidade quando aplicável
- período/filtro quando aplicável
- estado loading/empty/error

---

## 6. Dados normalizados

Features devem entregar dados em formato agnóstico.

Exemplo conceitual:

```dart
ChartData(
  series: [...],
  categories: [...],
  unit: 'R$',
)
```

---

## 7. Responsividade

O renderer deve adaptar:

- legenda
- labels
- densidade
- tooltip
- altura mínima

---

## 8. Acessibilidade

Todo gráfico deve ter:

- título textual
- descrição quando necessário
- tooltip legível
- fallback textual/tabela quando aplicável
- não depender apenas de cor

---

## 9. Exportação

Quando exportação visual for implementada, deve ser adicionada no nível do `ChartRenderer` ou `DelfosChartCard`, não em cada feature.

---

## 10. Troca de biblioteca

A abstração existe para permitir trocar `fl_chart`, `graphic` ou adicionar outro adapter sem reescrever dashboards.

Mudança relevante exige ADR.
