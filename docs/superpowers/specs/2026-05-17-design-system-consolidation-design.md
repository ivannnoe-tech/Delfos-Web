# Design System Consolidation — Spec

> Status: aprovado · Data: 2026-05-17
> Abordagem: Bottom-Up (Tokens → Micro-interações → Skeletons → Novos Primitivos)
> Escopo: lib/shared/widgets/, lib/core/theme/tokens.dart, lib/shared/layout/

---

## Contexto

O delfos-web possui Baseline Visual v1.0 (promovido 2026-05-16) com 27 shared
widgets, 6 states, 9 chart types e tokens completos. Faltam: skeleton loaders,
micro-interações (tudo instantâneo), e primitivos planejados no widget-catalog.md
(Table, KpiCard, Checkbox, Switch, Pagination, FilterBar).

Esta spec eleva o Design System para nível premium enterprise sem tocar em
features, sem criar execução real, sem violar Fase 1.

---

## Camada 1 — Expansão de Tokens

Arquivo: `lib/core/theme/tokens.dart` (~177 → ~210 linhas)

### Novos tokens

```
DelfosDurations
  + micro: 100ms
  + slow: 350ms
  + shimmer: 1500ms

DelfosCurves (novo)
  defaultCurve: Curves.easeOutCubic
  enterCurve: Curves.easeOut
  exitCurve: Curves.easeIn
  emphasizedCurve: Curves.easeInOutCubic

DelfosShadows
  + elevated: blur 16, offset 0,4 (hover state)
  + overlay: blur 24, offset 0,8 (modals/drawers)

DelfosRadius
  + xs: 4.0 (badges/chips)
  + xl: 16.0 (popovers/sheets)

DelfosIconSizes (novo)
  xs: 14, sm: 16, md: 20, lg: 24, xl: 32

DelfosOpacity
  + shimmer: 0.06
  + skeleton: 0.10
```

---

## Camada 2 — Micro-interações (13 animações)

### 7 hover/focus (widgets existentes)

| Widget | Efeito | Duração/Curva |
|---|---|---|
| DelfosCard | Hover: shadow hairline→elevated | fast + defaultCurve |
| CatalogEntityCard | Hover: shadow+bg muted. Selected: transição suave | fast + defaultCurve |
| DelfosButton | Hover: cor com AnimatedContainer | micro + enterCurve |
| DelfosBadge | Mount: fade-in sutil | fast + enterCurve |
| CatalogSearchField | Focus: bg+border transição suave | fast + defaultCurve |
| Sidebar items | Hover/selected: bg fade | fast + defaultCurve |
| DelfosToast | Slide-in da direita + fade | normal + defaultCurve |

### 6 premium (novos comportamentos)

| Animação | Widget | Efeito |
|---|---|---|
| Modal scale-in | DelfosModal | scale 0.95→1.0 + fade in; sai 1.0→0.97 + fade out |
| List stagger | CatalogEntityList | Cards em sequência (30ms delay), fade+slide 8px |
| Stat count-up | CatalogStatCard | Número anima 0→valor, ~400ms, easeOutCubic |
| Page content fade | DelfosPageScaffold | Opacidade 0→1 ao montar |
| Detail panel slide | CatalogDetailPanel | Fade+slide 12px da direita ao trocar item |
| Filter chip bounce | CatalogFilterChips | Scale 1.0→1.05→1.0 + cor transition |

### Padrão técnico

AnimatedContainer para transições de propriedade (shadow, color, padding).
TweenAnimationBuilder para one-shot (fade-in, scale-in).
AnimationController+Staggered para list stagger.
Todas as durações/curvas via tokens — zero valores inline.

---

## Camada 3 — Skeleton Loaders

Novos arquivos em `lib/shared/widgets/`:

### DelfosShimmer (wrapper)
- Widget que aplica gradiente animado horizontal (sweep left→right) em loop
- Duração: DelfosDurations.shimmer (1500ms), curva linear
- Implementação: ShaderMask + LinearGradient com AnimationController
- Todos os skeletons abaixo são filhos dele

### DelfosSkeletonLine
- Placeholder de texto (retângulo arredondado)
- Props: width (double?), height (default 12), lines (default 1)
- Múltiplas linhas: widths decrescentes (100%, 80%, 60%)

### DelfosSkeletonCircle
- Placeholder de avatar/ícone (círculo)
- Props: size (default 40)

### DelfosSkeletonCard
- Placeholder de CatalogEntityCard (título + 2 linhas + badges)
- Sem props — layout fixo que reflete o card real

### DelfosSkeletonTable
- Placeholder de tabela (header + rows)
- Props: rows (default 5), columns (default 3)

### DelfosSkeletonStatRow
- Placeholder de row de stat cards
- Props: count (default 3)
- Usa DelfosResponsiveGrid internamente

---

## Camada 4 — Novos Primitivos (6 widgets)

### DelfosTable
- Arquivo: `lib/shared/widgets/delfos_table.dart`
- Wrapper sobre DataTable com theming Delfos
- Props: columns (List<DelfosTableColumn>), rows (List<DelfosTableRow>),
  onSort, onRowTap, emptyState (Widget?), sortColumn, sortAscending
- DelfosTableColumn: label, flex, alignment, sortable
- DelfosTableRow: cells (List<Widget>), onTap
- Header: muted surface, label weight, sortable columns com ícone
- Rows: hover highlight (micro-interação), hairline dividers
- Empty: DelfosEmptyState integrado
- Light/dark: via theme

### DelfosKpiCard
- Arquivo: `lib/shared/widgets/delfos_kpi_card.dart`
- Métrica individual com rótulo, valor grande e trend
- Props: label, value (String), description, icon, tone,
  trend (up/down/neutral), trendLabel
- Valor: headlineMedium, titleWeight
- Trend: ícone ▲/▼/— + label, cor por direção (success/danger/muted)
- Count-up: anima valor numérico ao montar (se parseable)
- Light/dark: via theme

### DelfosCheckbox
- Arquivo: `lib/shared/widgets/delfos_checkbox.dart`
- Checkbox com label integrado
- Props: label, value (bool), onChanged, enabled (default true), tristate
- Visual: 18×18, radius xs, primary fill quando checked
- Disabled: opacity disabled, sem interação
- Animação: scale micro ao toggle

### DelfosSwitch
- Arquivo: `lib/shared/widgets/delfos_switch.dart`
- Toggle on/off com label e description opcional
- Props: label, value (bool), onChanged, enabled, description
- Visual: 36×20 track, 16×16 thumb com sombra
- Animação: thumb slide + color transition (fast + defaultCurve)

### DelfosPagination
- Arquivo: `lib/shared/widgets/delfos_pagination.dart`
- Controle de paginação
- Props: currentPage, totalItems, pageSize, onPageChanged,
  onPageSizeChanged, pageSizeOptions (default [10,20,50])
- Layout: "Exibindo X–Y de Z" (left) + page buttons (right)
- Max 5 page buttons visíveis + ellipsis
- Botões: 32×32, radius sm, current page: primary fill

### DelfosFilterBar
- Arquivo: `lib/shared/widgets/delfos_filter_bar.dart`
- Barra de filtros unificada (search + chips + dropdowns)
- Props: searchController, filters (List<DelfosFilterConfig>),
  onChanged, activeFilters (Map<String, dynamic>)
- DelfosFilterConfig: key, label, options (List<String>), multiSelect
- Filtro ativo: chip primary tonal com ✕ para remover
- Filtro inativo: chip outline com ▾
- Search: CatalogSearchField existente integrado
- Wrap layout para responsive

---

## Arquivos criados/modificados

### Modificados
- `lib/core/theme/tokens.dart` (expansão)
- `lib/core/theme/app_theme.dart` (dialog transition, table theme)
- `lib/shared/widgets/delfos_card.dart` (hover animation)
- `lib/shared/widgets/delfos_button.dart` (hover transition)
- `lib/shared/widgets/delfos_badge.dart` (mount fade)
- `lib/shared/widgets/delfos_modal.dart` (scale-in transition)
- `lib/shared/widgets/delfos_toast.dart` (slide-in)
- `lib/shared/widgets/delfos_states.dart` (re-export skeletons)
- `lib/shared/widgets/catalog/catalog_entity_card.dart` (hover+selected)
- `lib/shared/widgets/catalog/catalog_entity_list.dart` (list stagger)
- `lib/shared/widgets/catalog/catalog_detail_panel.dart` (slide transition)
- `lib/shared/widgets/catalog/catalog_stat_card.dart` (count-up)
- `lib/shared/widgets/catalog/catalog_search_field.dart` (focus transition)
- `lib/shared/widgets/catalog/catalog_filter_chips.dart` (chip bounce)
- `lib/shared/layout/delfos_sidebar.dart` (hover/selected transition)
- `lib/shared/layout/delfos_page_scaffold.dart` (page fade)
- `lib/shared/widgets/delfos_widgets.dart` (barrel exports)
- `docs/widget-catalog.md` (atualizar status)
- `docs/design-system.md` (documentar novos tokens e componentes)

### Criados
- `lib/shared/widgets/delfos_shimmer.dart`
- `lib/shared/widgets/delfos_skeleton_line.dart`
- `lib/shared/widgets/delfos_skeleton_circle.dart`
- `lib/shared/widgets/delfos_skeleton_card.dart`
- `lib/shared/widgets/delfos_skeleton_table.dart`
- `lib/shared/widgets/delfos_skeleton_stat_row.dart`
- `lib/shared/widgets/delfos_table.dart`
- `lib/shared/widgets/delfos_kpi_card.dart`
- `lib/shared/widgets/delfos_checkbox.dart`
- `lib/shared/widgets/delfos_switch.dart`
- `lib/shared/widgets/delfos_pagination.dart`
- `lib/shared/widgets/delfos_filter_bar.dart`

---

## Validação

- `flutter analyze` deve passar sem warnings
- `flutter test` deve passar (testes existentes não quebram)
- Light e dark theme validados
- Nenhuma execução real criada
- Nenhuma ADR de Fase 2 violada
- Todos os widgets usam tokens — zero valores inline
- Arquivos ≤300 linhas (alvo); justificar se >450
