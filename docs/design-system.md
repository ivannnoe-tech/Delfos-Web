# Design System — Delfos Web

> Status: documento normativo  
> Fonte visual principal: `delfos-api/DESIGN.md`.  
> Referência de composição das telas: `docs/layout-base-reference.md`
> (**Baseline Visual v0.1** — baseline oficial, refinamento em consolidação).

---

## 1. Objetivo

Garantir consistência visual e acelerar desenvolvimento sem criar componentes soltos por tela.

---

## 2. Localização

```text
lib/shared/widgets/
lib/shared/layout/
lib/core/theme/
```

---

## 3. Tokens

Tokens obrigatórios:

- `DelfosColors`
- `DelfosSpacing`
- `DelfosRadius`
- `DelfosShadows`
- `DelfosTypography`
- `DelfosOpacity`
- `DelfosBreakpoints`

Os nomes finais podem variar, mas a separação semântica deve existir.
No foundation atual, esses tokens cobrem superfícies, estados semânticos,
contraste claro/escuro, espaçamentos, raios, elevação discreta e pesos
tipográficos básicos. Refinamentos futuros devem evoluir esses tokens em vez
de introduzir cores ou estilos locais nas features.

---

## 4. Componentes base

Componentes iniciais:

- `DelfosButton`
- `DelfosIconButton`
- `DelfosCard`
- `DelfosInput`
- `DelfosSelect`
- `DelfosCheckbox`
- `DelfosSwitch`
- `DelfosBadge`
- `DelfosTable`
- `DelfosModal`
- `DelfosDrawer`
- `DelfosTabs`
- `DelfosPagination`
- `DelfosFilterBar`
- `DelfosToolbar`

---

## 5. Layouts

- `DelfosAppShell`
- `DelfosSidebar`
- `DelfosTopbar`
- `DelfosPageHeader`
- `DelfosPageScaffold`
- `DelfosResponsiveGrid`

---

## 6. Estados

- `DelfosLoadingState`
- `DelfosEmptyState`
- `DelfosErrorState`
- `DelfosPermissionState`
- `DelfosConfigurationState`

---

## 7. Botões

Variações:

- primary
- secondary
- ghost
- destructive
- link

Regras:

- ação principal única por contexto
- ação destrutiva sempre visualmente distinta
- loading impede duplo clique
- ícone não substitui label em ação crítica

---

## 8. Cards

Cards devem ter:

- título claro
- conteúdo com respiro
- estado de loading se carregar dados
- ação contextual quando necessário
- borda/sombra discreta

---

## 9. Tabelas

Tabelas devem suportar:

- loading
- empty
- erro
- paginação
- ordenação
- alinhamento numérico
- ações por linha
- responsividade mínima

---

## 10. Formulários

Campos devem ter:

- label
- helper/error text
- estado disabled
- validação visual
- foco acessível

---

## 11. White label

White label entra via tokens de tema, não via cor direta nos componentes.

---

## 12. Testes

Componentes compartilhados devem ter widget tests para:

- tema claro
- tema escuro
- estado disabled/loading/error quando aplicável
