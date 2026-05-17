# Semantic Analytics Builder — Spec

> Status: aprovado · Data: 2026-05-17
> Escopo: data_catalog/query_definitions — UX semantic-first sem execução real

---

## Contexto

O query builder atual usa DelfosModal (720px) com JSON textareas para métricas,
dimensões, filtros e sorts. Sem semantic types, sem field pickers, sem sugestão
de visualização. Esta spec transforma o builder numa experiência semantic-first
premium mantendo tudo declarativo (Fase 1).

---

## 1. Drawer com 5 tabs semânticas

Trocar DelfosModal por Drawer 720px com TabBar:

| Tab | Conteúdo |
|---|---|
| Análise | Dataset selector + key/name/desc + status/type + tags |
| Métricas | Visual metric editor (substitui JSON textarea) |
| Dimensões | Visual dimension editor (substitui JSON textarea) |
| Filtros + Ordem | Visual filter editor + sort editor + time field + granularidades + limite |
| Resumo | Query summary + visualization suggestion + governance badges + readiness |

---

## 2. Metric Editor Visual

Novo: `query_definition_metric_editor.dart` (~200 lines)

Form state: `QueryMetricFormState`
- keyController, labelController, fieldController
- aggregation: sum/avg/count/min/max/count_distinct
- format: number/currency_brl/percentage/decimal

UI por métrica (card visual):
- Ícone 📊 + label bold + aggregation badge (success tone)
- Row: Key (160w), Label (200w), Field (200w)
- Row: Aggregation (select, 160w), Format (select, 160w)
- Remove button

---

## 3. Dimension Editor Visual

Novo: `query_definition_dimension_editor.dart` (~180 lines)

Form state: `QueryDimensionFormState`
- keyController, labelController, fieldController
- type: string/number/date/boolean/categorical/geographic

UI por dimensão (card visual):
- Ícone 📐 + label bold + type badge (info tone)
- Row: Key (160w), Label (200w), Field (200w)
- Row: Type (select, 160w)
- Remove button

---

## 4. Filter + Sort Editor Visual

Novo: `query_definition_filter_sort_editor.dart` (~250 lines)

### Filters
Form state: `QueryFilterFormState`
- keyController, labelController, fieldController
- operator: eq/ne/gt/lt/gte/lte/in/between/contains
- required_: bool

### Sorts
Form state: `QuerySortFormState`
- fieldController
- direction: asc/desc

---

## 5. Visualization Suggestion

Novo: `query_definition_visualization_suggestion.dart` (~120 lines)

Analisa estrutura declarativa (count metrics, dimensions, has time field):
- 1 métrica, 0 dimensões → sugere KPI
- 1+ métricas, time field → sugere Série temporal
- 1+ métricas, 1 dimensão → sugere Ranking/Bar
- multi-dimensão → sugere Tabela
- fallback → Tabela

UI: row de cards clicáveis com ícone + label + hint. Card sugerido highlighted.
Somente informativo — não persiste escolha.

---

## 6. Governance Badges

Novo: `query_definition_governance_badges.dart` (~80 lines)

Badges baseados no status da query:
- draft → 📝 Draft (warning)
- active → ✓ Ativo (success)
- inactive → ⏸ Inativo (neutral)
- archived → 📦 Arquivado (neutral)

Mais badges futuros (sem valor ainda, placeholders):
- Sem owner → 👤 Sem responsável (neutral)
- Sem certificação → Não certificado (neutral)

---

## 7. Query Summary Card

Novo: `query_definition_summary_card.dart` (~150 lines)

Resumo visual da definição:
- Dataset name + key + badge
- Contagem: N métricas, N dimensões, N filtros, N sorts
- Time field (se definido) + granularidades
- Status + tipo
- Readiness inline (dataset resolvido, mappings ok)
- Lineage: dataset → field mappings → query definition

---

## Arquivos criados

| Arquivo | Linhas est. |
|---|---|
| `query_definition_form_drawer.dart` | ~300 |
| `query_definition_metric_editor.dart` | ~200 |
| `query_definition_metric_state.dart` | ~80 |
| `query_definition_dimension_editor.dart` | ~180 |
| `query_definition_dimension_state.dart` | ~70 |
| `query_definition_filter_sort_editor.dart` | ~250 |
| `query_definition_filter_sort_state.dart` | ~100 |
| `query_definition_visualization_suggestion.dart` | ~120 |
| `query_definition_governance_badges.dart` | ~80 |
| `query_definition_summary_card.dart` | ~150 |

## Arquivos modificados

| Arquivo | Mudança |
|---|---|
| `query_definitions_page.dart` | FormDialog → FormDrawer |
| `query_definition_form_models.dart` | +semantic constants (aggregations, dim types, operators) |
| `query_definition_detail_panel.dart` | +governance badges, +visualization suggestion |

## Validação

- flutter analyze: 0 issues
- flutter test: todos passando
- Nenhuma execução real
- Sem SQL, sem runtime, sem dispatch
- Tudo declarativo, foundation-first
