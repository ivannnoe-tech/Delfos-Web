# Catálogo de Widgets — Delfos Web

> Status: catálogo inicial. Deve ser atualizado quando novos componentes compartilhados forem criados.
>
> Como esses widgets compõem o layout base das telas: ver
> `docs/layout-base-reference.md` (**Baseline Visual v1.0**, oficial).

---

## Legenda de status

Cada widget do catálogo recebe um status explícito:

- `Implementado` — existe em `lib/shared/widgets/` ou `lib/shared/layout/` / `lib/shared/charts/` e é usado.
- `Planejado` — previsto e com escopo provável, mas ainda sem código no repositório.
- `Não iniciado` — aspiracional/idealizado; ainda não há decisão de implementação.
- `Depreciado` — existiu ou foi planejado, mas não deve mais ser usado.

Widgets não verificáveis no código atual são marcados como `Planejado` com nota.

---

## 1. Layout

| Widget                 | Uso                                                   | Status       |
| ---------------------- | ----------------------------------------------------- | ------------ |
| `DelfosAppShell`       | estrutura geral da aplicação                          | Implementado |
| `DelfosSidebar`        | navegação lateral                                     | Implementado |
| `DelfosTopbar`         | barra superior                                        | Implementado |
| `DelfosPageScaffold`   | base de página                                        | Implementado |
| `DelfosPageHeader`     | título, descrição e ações                             | Implementado |
| `DelfosResponsiveGrid` | grid responsivo                                       | Implementado |
| `CatalogPageScaffold`  | base administrativa compacta para paginas de catalogo | Implementado |
| `CatalogTwoPaneLayout` | lista + painel lateral responsivo para detalhes       | Implementado |

---

## 2. Ações

| Widget                 | Uso                       | Status       |
| ---------------------- | ------------------------- | ------------ |
| `DelfosButton`         | botão padrão              | Implementado |
| `DelfosIconButton`     | ação compacta com ícone   | Implementado |
| `DelfosToolbar`        | agrupamento de ações      | Planejado    |
| `DelfosDropdownAction` | menu de ações secundárias | Não iniciado |

---

## 3. Formulários

| Widget                  | Uso                     | Status       |
| ----------------------- | ----------------------- | ------------ |
| `DelfosInput`           | texto                   | Implementado |
| `DelfosSelect`          | seleção                 | Implementado |
| `DelfosMultiSelect`     | seleção múltipla        | Não iniciado |
| `DelfosCheckbox`        | booleano                | Não iniciado |
| `DelfosSwitch`          | liga/desliga            | Não iniciado |
| `DelfosDateRangePicker` | período                 | Não iniciado |
| `DelfosFieldError`      | erro de campo           | Planejado    |
| `CatalogSearchField`    | busca local de catalogo | Implementado |

---

## 4. Dados

| Widget               | Uso                                             | Status       |
| -------------------- | ----------------------------------------------- | ------------ |
| `DelfosCard`         | bloco de conteúdo                               | Implementado |
| `DelfosBadge`        | status/label                                    | Implementado |
| `DelfosKpiCard`      | indicador numérico                              | Planejado    |
| `DelfosTable`        | tabela                                          | Planejado    |
| `DelfosPagination`   | paginação                                       | Não iniciado |
| `DelfosFilterBar`    | filtros                                         | Planejado    |
| `CatalogToolbar`     | busca local, filtros e resumo de resultados     | Implementado |
| `CatalogEntityCard`  | card/lista hibrido para entidades de catalogo   | Implementado |
| `CatalogEntityList`  | listagem de entidades de catalogo               | Implementado |
| `CatalogDetailPanel` | painel lateral de detalhes declarativos         | Implementado |
| `CatalogPageHeader`  | cabecalho de pagina de catalogo                 | Implementado |
| `CatalogFilterChips` | chips de filtro de catalogo                     | Implementado |
| `CatalogBadge`       | badge compacto com tom semantico para catalogos | Implementado |
| `CatalogStatCard`    | contador/resumo compacto de cabecalho           | Implementado |
| `CatalogIconWrap`    | chip de icone tonal (icon-wrap da referencia)   | Implementado |

> `CatalogEntityCard` aceita, alem de `metrics`, os campos opcionais
> `leadingIcon`/`leadingTone` (chip `CatalogIconWrap`), `keyMono` (linha de
> chave em fonte mono, `.key-mono`) e `metaItems` (linha de metadados inline
> separada por `·`, `.meta-line`) — densidade alinhada ao `.entity-row` da
> referencia visual. `CatalogDetailPanel` aceita `leadingIcon`/`leadingTone` e
> `keyMono` (pill mono no cabecalho, `.detail-panel-head .key-mono`).
>
> Os componentes de detalhe declarativo (`CatalogDetailRow`, `CatalogDetailChips`,
> `CatalogDetailLabel`, `CatalogDetailTable`, `CatalogMetadataBlock`) também estão
> `Implementado` e vivem em `lib/shared/widgets/catalog/catalog_detail_components.dart`.

---

## 5. Feedback

| Widget                     | Uso                              | Status       |
| -------------------------- | -------------------------------- | ------------ |
| `DelfosLoadingState`       | carregamento                     | Implementado |
| `DelfosEmptyState`         | sem dados                        | Implementado |
| `DelfosErrorState`         | erro                             | Implementado |
| `DelfosPermissionState`    | sem permissão                    | Implementado |
| `DelfosConfigurationState` | configuração incompleta          | Implementado |
| `DelfosSuccessState`       | sucesso                          | Implementado |
| `CatalogErrorView`         | erro contextualizado de catalogo | Implementado |
| `DelfosToast`              | feedback rápido transitório      | Implementado |

> Os 6 estados compartilhados (`DelfosLoadingState`, `DelfosEmptyState`,
> `DelfosErrorState`, `DelfosPermissionState`, `DelfosConfigurationState`,
> `DelfosSuccessState`) vivem em `lib/shared/widgets/delfos_states.dart` e
> compartilham o mesmo container interno (`_StateContainer`): card de
> superfície com borda hairline, chip de ícone tonal, título e descrição
> hierárquicos e ação opcional alinhada. `DelfosSuccessState` recebe
> `title`, `description` e `action` opcional — o estado `success` oficial do
> produto (ex.: resultado de preview/demo-execute concluído).

### 5.1 DelfosToast — feedback transitório

`DelfosToast` (`lib/shared/widgets/delfos_toast.dart`) é o toast/snackbar
padrão do Design System, renderizado via `ScaffoldMessenger` como card
flutuante: superfície clara, borda hairline, faixa de acento à esquerda,
ícone tonal, título opcional, mensagem, ação inline opcional e botão de
fechar — alinhado à linguagem `.demo-notice` da referência visual canônica.
Seguro em tema claro e escuro.

Tons suportados (`DelfosToastTone`): `success`, `info`, `warning`, `danger`.

API auxiliar:

```dart
DelfosToast.showSuccess(context, message: 'Alteração salva');
DelfosToast.showError(context, message: 'Não foi possível salvar.');
DelfosToast.showInfo(context, message: 'Item arquivado', actionLabel: 'Desfazer', onAction: ...);
DelfosToast.showWarning(context, message: 'Revise a configuração.');
// genérico:
DelfosToast.show(context, message: '...', tone: DelfosToastTone.info);
```

Regras de uso:

- usar apenas onde já existe um feedback equivalente — não inventar fluxos novos;
- a mensagem deve chegar já sanitizada: o toast **nunca** renderiza segredos,
  tokens, senhas, admin keys, connection strings ou credenciais;
- duração padrão segura (`DelfosToast.defaultDuration`, 4s); um toast visível
  é substituído pelo próximo.

---

## 6. Overlays

| Widget          | Uso                       | Status       |
| --------------- | ------------------------- | ------------ |
| `DelfosModal`   | decisão focada            | Implementado |
| `DelfosDrawer`  | edição lateral/contextual | Implementado |
| `DelfosPopover` | opções curtas             | Não iniciado |
| `DelfosTooltip` | ajuda contextual          | Não iniciado |

---

## 7. Gráficos

| Widget              | Uso                    | Status       |
| ------------------- | ---------------------- | ------------ |
| `ChartRenderer`     | abstração central      | Implementado |
| `DelfosChartCard`   | card padrão de gráfico | Implementado |
| `DelfosChartLegend` | legenda padronizada    | Planejado    |

---

## 8. Regra de atualização

Ao criar widget compartilhado:

- adicionar neste catálogo com o status correto
- atualizar o status quando o widget sair de `Planejado`/`Não iniciado` para `Implementado`
- criar exemplo básico
- testar tema claro/escuro
- documentar estados suportados
- evitar acoplamento com feature específica

---

## 9. Acessibilidade dos componentes (Fase G)

Hardening defensivo aplicado na Fase G (sem refatoração ampla de a11y):

- `DelfosSidebar`: cada item de navegação expõe `Semantics(button + selected)`
  — a rota ativa é anunciada para tecnologia assistiva mesmo com a sidebar
  pintada em canvas.
- `CatalogSearchField`: a ação de limpar é um botão acessível
  (`Semantics(button)` + `Tooltip`), alcançável por foco e leitor de tela.
- `DelfosModal` / `DelfosDrawer`: botão de fechar com `tooltip` (`Fechar`).
- `DelfosToast`: botão de fechar com ícone padrão; mensagem renderizada
  verbatim — o widget nunca injeta segredo.

Cobertura de teste dark-theme adicionada/confirmada na Fase G para
`DelfosModal`, `DelfosDrawer`, `DelfosSidebar`, `CatalogEntityCard`,
`CatalogDetailPanel`, `CatalogIconWrap`, `CatalogSearchField`, `DelfosInput`,
`DelfosSelect`, `DelfosToast`, estados canônicos e o item de timeline do
Runtime Monitor.

### 9.1 Semântica de overlays (Fase G.1)

Reforço incremental da semântica de overlays (sem mudança de API pública):

- `DelfosModal` / `DelfosDrawer`: o título do overlay é exposto como
  cabeçalho acessível (`Semantics(header: true)`) — tecnologia assistiva
  anuncia a finalidade do modal/painel. O botão de fechar permanece um
  `IconButton` nomeado por `tooltip: 'Fechar'`.
- `DelfosToast`: o corpo é uma live region (`Semantics(liveRegion: true)`),
  para feedback transitório ser anunciado sem roubar foco. A faixa de acento
  decorativa fica fora da árvore de semântica (`ExcludeSemantics`) para não
  virar ruído. Mensagem, ação inline e botão de fechar permanecem
  acessíveis; o widget nunca injeta segredo.

Pendências de a11y maiores (redesenho) seguem fora de escopo até validação
humana explícita.
