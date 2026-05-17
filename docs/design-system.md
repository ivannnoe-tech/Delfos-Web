# Design System — Delfos Web

> Status: documento normativo  
> Fonte visual principal: `delfos-api/DESIGN.md`.  
> Referência de composição das telas: `docs/layout-base-reference.md`
> (**Baseline Visual v1.0** — baseline oficial, promovido em 2026-05-16).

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

**4 estados são o mínimo obrigatório por tela de dados** (`loading`, `empty`,
`error`, `permission`); **existem 6 widgets de estado compartilhados** — os 4
obrigatórios mais `DelfosSuccessState` e `DelfosConfigurationState`. Todos
vivem em `lib/shared/widgets/delfos_states.dart` e dividem o mesmo container
interno.

A descrição completa dos 6 widgets de estado e de `DelfosToast` (feedback
transitório) é mantida em **`docs/widget-catalog.md` §5/§5.1** — esta seção é
apenas um ponteiro para evitar duplicação. Ver também `AGENTS.md` §9 para a
regra de obrigatoriedade.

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

A Fase G (testes visuais/E2E — hardening defensivo) reforçou esta cobertura:
testes dark-theme adicionados onde faltava (`DelfosModal`, `DelfosSidebar`,
`CatalogEntityCard`, `CatalogDetailPanel`, item de timeline do Runtime
Monitor) e correções pequenas de acessibilidade/foco (estado `selected` da
sidebar e ação de limpar do `CatalogSearchField` como botão acessível). O
tema claro permanece primário; o claro/escuro do shell vive em canvas, então
a confirmação visual de claro/escuro continua um check humano. Detalhes em
`docs/widget-catalog.md` §9 e no registro histórico das Fases A–G.3 do
`CHANGELOG.md`.

A Fase G.1 reforçou a semântica de overlays: `DelfosModal`/`DelfosDrawer`
expõem o título como cabeçalho acessível (`Semantics(header: true)`),
`DelfosToast` virou live region (`Semantics(liveRegion: true)`) com a faixa
de acento decorativa fora da árvore de semântica (`ExcludeSemantics`), e a
cobertura de feedback/builder foi ampliada em `flutter test` e E2E. Sem
mudança de API pública. Detalhes em `docs/widget-catalog.md` §9.1,
`docs/e2e-web-testing.md` §9.3-9.4 e no `CHANGELOG.md` (Fases A–G.3).
