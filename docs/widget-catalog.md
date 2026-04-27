# Catálogo de Widgets — Delfos Web

> Status: catálogo inicial. Deve ser atualizado quando novos componentes compartilhados forem criados.

---

## 1. Layout

| Widget | Uso |
|---|---|
| `DelfosAppShell` | estrutura geral da aplicação |
| `DelfosSidebar` | navegação lateral |
| `DelfosTopbar` | barra superior |
| `DelfosPageScaffold` | base de página |
| `DelfosPageHeader` | título, descrição e ações |
| `DelfosResponsiveGrid` | grid responsivo |
| `CatalogPageScaffold` | base administrativa compacta para paginas de catalogo |
| `CatalogTwoPaneLayout` | lista + painel lateral responsivo para detalhes |

---

## 2. Ações

| Widget | Uso |
|---|---|
| `DelfosButton` | botão padrão |
| `DelfosIconButton` | ação compacta com ícone |
| `DelfosToolbar` | agrupamento de ações |
| `DelfosDropdownAction` | menu de ações secundárias |

---

## 3. Formulários

| Widget | Uso |
|---|---|
| `DelfosInput` | texto |
| `DelfosSelect` | seleção |
| `DelfosMultiSelect` | seleção múltipla |
| `DelfosCheckbox` | booleano |
| `DelfosSwitch` | liga/desliga |
| `DelfosDateRangePicker` | período |
| `DelfosFieldError` | erro de campo |

---

## 4. Dados

| Widget | Uso |
|---|---|
| `DelfosCard` | bloco de conteúdo |
| `DelfosKpiCard` | indicador numérico |
| `DelfosTable` | tabela |
| `DelfosPagination` | paginação |
| `DelfosBadge` | status/label |
| `DelfosFilterBar` | filtros |
| `CatalogToolbar` | busca local, filtros e resumo de resultados |
| `CatalogEntityCard` | card/lista hibrido para entidades de catalogo |
| `CatalogDetailPanel` | painel lateral de detalhes declarativos |
| `CatalogBadge` | badge compacto com tom semantico para catalogos |
| `CatalogStatCard` | contador/resumo compacto de cabecalho |

---

## 5. Feedback

| Widget | Uso |
|---|---|
| `DelfosLoadingState` | carregamento |
| `DelfosEmptyState` | sem dados |
| `DelfosErrorState` | erro |
| `DelfosPermissionState` | sem permissão |
| `DelfosConfigurationState` | configuração incompleta |
| `DelfosToast` | feedback rápido |

---

## 6. Overlays

| Widget | Uso |
|---|---|
| `DelfosModal` | decisão focada |
| `DelfosDrawer` | edição lateral/contextual |
| `DelfosPopover` | opções curtas |
| `DelfosTooltip` | ajuda contextual |

---

## 7. Gráficos

| Widget | Uso |
|---|---|
| `DelfosChartCard` | card padrão de gráfico |
| `ChartRenderer` | abstração central |
| `DelfosChartLegend` | legenda padronizada |

---

## 8. Regra de atualização

Ao criar widget compartilhado:

- adicionar neste catálogo
- criar exemplo básico
- testar tema claro/escuro
- documentar estados suportados
- evitar acoplamento com feature específica
