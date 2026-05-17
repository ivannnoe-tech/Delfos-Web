# Baseline Visual v1.0 — Layout Base (`delfos-web`)

> Status: **Baseline Visual v1.0 — oficial.** Promovido de v0.1 para v1.0 em
> **2026-05-16** pela Baseline Visual v1.0 Review. O gate objetivo da promoção
> vive em `docs/baseline-visual-v1-checklist.md`. É o baseline visual
> obrigatório do produto. A estrutura do shell, a camada de tokens e os
> componentes do Design System estão maduros e consistentes com a referência
> visual canônica. O refinamento premium fino (micro-interações por token,
> família mono `JetBrains Mono`, granularidade dos tokens de borda dark) segue
> como **evolução pós-v1.0**, não como bloqueio.
> Escopo: `delfos-web` (Flutter Web).
> Fontes canônicas: `docs/design-system.md`, `docs/widget-catalog.md`,
> `lib/core/theme/tokens.dart`, `docs/responsive-checklist.md`,
> `docs/accessibility.md`, `DESIGN.md`.
> Referência visual canônica local: `docs/visual-reference/` — mockups que
> definem a aparência premium alvo (ver `docs/visual-reference/README.md`).

---

## 1. Status do layout base

O layout base é o **Baseline Visual v1.0 oficial** do produto `delfos-web`:
shell (sidebar, topbar), grid responsivo e os widgets do Design System que
compõem as telas.

Pontos importantes de leitura honesta deste status:

- **É o baseline oficial e obrigatório.** Toda tela nova ou alteração visual
  relevante **deve** seguir o Baseline Visual v1.0. Não é opcional.
- **A estrutura está madura.** As Fases A–G de aplicação visual (ver §5.2)
  foram concluídas: tokens, shell, componentes, telas de catálogo, builders,
  estados/feedback e cobertura de testes/E2E. A Baseline Visual v1.0 Review
  (2026-05-16) validou o gate de `docs/baseline-visual-v1-checklist.md`.
- **Refinamento premium fino segue evoluindo.** Micro-interações consolidadas
  por token, família mono `JetBrains Mono` e granularidade de tokens de borda
  dark são **evolução pós-v1.0** — não bloqueiam a v1.0 e evoluem via tokens.
- A foundation atual é um **alicerce técnico funcional**: o design visual
  evolui via tokens e Design System, nunca via estilo local em `features/`
  (ver `AGENTS.md` seção 5).

Este documento **não duplica** `docs/design-system.md` nem
`docs/widget-catalog.md`: ele descreve o padrão de forma objetiva e aponta a
fonte canônica de cada item.

---

## 2. Como telas futuras devem seguir o layout base

Regra central:

- **Toda tela nova ou alterada segue o layout base.** Composição de shell,
  grid, espaçamento, cards, botões, inputs, dialogs e estados deve reaproveitar
  o padrão descrito aqui e os componentes do Design System.
- **Tela freestyle é proibida.** Criar tela fora do padrão (layout próprio,
  componentes soltos, espaçamento ad hoc) **não é permitido sem validação
  humana explícita**.
- Componente visual de uso comum **nasce** em `lib/shared/widgets/`, nunca
  dentro de `features/` (ver `AGENTS.md` seção 6).

Antes de criar/alterar tela, ler: este documento + `docs/design-system.md` +
`docs/widget-catalog.md`.

---

## 3. Padrão atual por área

Para cada item: descrição objetiva do padrão + fonte canônica. Detalhes de
implementação e status de cada widget vivem nas fontes apontadas.

### 3.1 Sidebar

- Navegação lateral expansível/recolhível, consistente entre telas.
- Componente: `DelfosSidebar` dentro de `DelfosAppShell`.
- Fonte: `docs/design-system.md` §5, `docs/widget-catalog.md` §1.

### 3.2 Topbar / header

- Topbar superior com altura e alinhamento consistentes; `DelfosPageHeader`
  para título, descrição e ações da página.
- Componentes: `DelfosTopbar`, `DelfosPageHeader`, `DelfosPageScaffold`.
- Fonte: `docs/design-system.md` §5, `docs/widget-catalog.md` §1, `DESIGN.md` §3.

### 3.3 Grid responsivo

- Área de conteúdo organizada por grid responsivo; sem quebra em
  tablet/mobile.
- Componente: `DelfosResponsiveGrid`.
- Fonte: `docs/widget-catalog.md` §1, `docs/responsive-checklist.md`,
  `docs/frontend-architecture.md` §9 (breakpoints).

### 3.4 Spacing

- Espaçamento sempre por tokens semânticos; nada de valores soltos por tela.
- Fonte: `lib/core/theme/tokens.dart` (`DelfosSpacing`),
  `docs/design-system.md` §3.

### 3.5 Cards

- Card com título claro, conteúdo com respiro, borda/sombra discreta e estado
  de loading quando carrega dados.
- Componentes: `DelfosCard`, variantes de catálogo (`CatalogEntityCard`,
  `CatalogStatCard`).
- Fonte: `docs/design-system.md` §8, `docs/widget-catalog.md` §4.

### 3.6 Botões

- Variações `primary`, `secondary`, `ghost`, `destructive`, `link`; ação
  principal única por contexto; destrutiva visualmente distinta; loading impede
  duplo clique.
- Componente: `DelfosButton` (e `DelfosIconButton`).
- Fonte: `docs/design-system.md` §7, `docs/widget-catalog.md` §2.

### 3.7 Inputs

- Campos com label, helper/error text, estado disabled, validação visual e
  foco acessível.
- Componentes: `DelfosInput`, `DelfosSelect`, `DelfosCheckbox`, `DelfosSwitch`.
- Fonte: `docs/design-system.md` §10, `docs/widget-catalog.md` §3.

### 3.8 Dialogs

- Decisão focada via modal; edição lateral/contextual via drawer; ambos cabem
  na tela e permitem scroll.
- Componentes: `DelfosModal`, `DelfosDrawer`.
- Fonte: `docs/design-system.md` §5, `docs/widget-catalog.md` §6,
  `docs/responsive-checklist.md`.

### 3.9 Estados loading / empty / error / success / permission

- Estados canônicos de UI do produto: **loading, empty, error, permission,
  success**; telas que dependem de configuração externa também preveem
  **configuração incompleta**.
- Componentes: `DelfosLoadingState`, `DelfosEmptyState`, `DelfosErrorState`,
  `DelfosPermissionState`, `DelfosConfigurationState`, `DelfosSuccessState` —
  os 6 estados canônicos compartilham o mesmo container (Fase F).
- Fonte: `AGENTS.md` §9, `docs/design-system.md` §6,
  `docs/widget-catalog.md` §5.

### 3.10 Feedback visual

- Feedback rápido e mensagens de erro padronizadas, com `requestId` /
  `correlationId` quando disponíveis.
- Componentes: `CatalogErrorView`, `DelfosToast` (toast/snackbar padrão,
  Fase F — tons success/info/warning/danger, live region acessível).
- Fonte: `docs/widget-catalog.md` §5, `docs/frontend-architecture.md` §3.

### 3.11 Responsividade

- Prioridade desktop web; sem quebrar em tablet/mobile; tabelas com estratégia
  de overflow; gráficos redimensionam sem cortar labels essenciais.
- Fonte: `docs/responsive-checklist.md`, `docs/frontend-architecture.md` §9.

### 3.12 Acessibilidade básica

- Contraste suficiente em tema claro/escuro; foco visível; navegação por
  teclado considerada; cor não é o único meio de comunicar informação.
- Fonte: `docs/accessibility.md`.

### 3.13 Aparência premium limpa e corporativa

- Visual limpo, corporativo e consistente: hierarquia clara, elevação
  discreta, white-label sempre via tokens de tema (nunca cor direta).
- Fonte: `DESIGN.md`, `delfos-api/DESIGN.md`, `docs/design-system.md` §11.
- Observação: o refinamento premium final ainda está em consolidação — este
  item evolui junto com os tokens, não com estilos locais nas features.

---

## 4. Regra para o agent

- O agent **deve seguir o layout base** sempre que criar ou alterar uma tela:
  reaproveitar shell, grid, componentes do Design System e os padrões da
  seção 3.
- Pequenos ajustes dentro do padrão são permitidos.
- **Alteração profunda do padrão visual premium é stop condition.** Mudar a
  estrutura do shell, redefinir o sistema de grid, introduzir um novo padrão
  visual ou criar tela freestyle exige **parar e pedir validação humana**.
  Fonte canônica das stop conditions: `delfos-api/docs/agent-stop-conditions.md`
  (e `AGENTS.md` §13 deste repositório).

---

## 5. Manutenção e versionamento deste documento

- Atualizar quando o layout base evoluir (novo componente de shell, mudança de
  grid, consolidação de detalhe premium).
- Não transformar este documento em cópia de `docs/design-system.md` ou
  `docs/widget-catalog.md`: manter como **referência + ponteiros**.
- O layout base é **Baseline Visual v1.0**. Uma futura v1.1/v2.0 só se
  justifica com uma nova rodada de Review documentada e revisão humana.

### 5.1 Resultado da Baseline Visual v1.0 Review

O Baseline Visual foi **promovido de v0.1 para v1.0 em 2026-05-16**. O checklist
objetivo e auditável do gate vive em `docs/baseline-visual-v1-checklist.md` — é
a referência operacional do Review.

Critérios estruturais — **atendidos**:

- [x] Sidebar definida (`DelfosSidebar` / `DelfosAppShell`).
- [x] Topbar / header definido (`DelfosTopbar`, `DelfosPageHeader`).
- [x] Grid e spacing definidos (`DelfosResponsiveGrid`, tokens `DelfosSpacing`).
- [x] Cards, botões, inputs e dialogs definidos no Design System.
- [x] Estados loading / empty / error / permission / configuração / success.
- [x] Responsividade mínima definida (`docs/responsive-checklist.md`).
- [x] Acessibilidade básica definida (`docs/accessibility.md`).
- [x] Playwright smoke cobrindo shell e navegação (`e2e:web`) + integrado
      (`e2e:web:integrated`).
- [x] Flutter tests cobrindo os widgets principais (`flutter test`).

> Contagem de testes (Flutter / `e2e:web` / `e2e:web:integrated`): a fonte
> única de verdade é o [`CHANGELOG.md`](../CHANGELOG.md) (seção `[Unreleased]`).
> Este documento não repete números próprios.
- [x] Tokens conferidos contra a referência canônica — match exato de cores,
      spacing, radius e breakpoints.
- [x] Zero cor hardcoded em `features/`; zero tela freestyle.
- [x] `DelfosToast` implementado e padronizado (Fase F).
- [x] `DelfosSuccessState` dedicado — 6º estado canônico (Fase F).

Pendências **aceitas** (não bloqueiam a v1.0 — evolução pós-v1.0):

- Refinamento premium fino: micro-interações consolidadas por token,
  granularidade de tokens de borda dark, família mono `JetBrains Mono`.
- Validação visual humana de tema claro/escuro — **requisito operacional**: o
  shell vive em canvas (Flutter Web), não amostrável por DOM; revisão humana
  antes de cada release relevante.
- Toast/feedback E2E de navegador sem gatilho seguro/determinístico —
  cobertura determinística em `flutter test` (ver `e2e-web-testing.md` §9.4).
- Dialogs grandes dos builders (≈469–501 linhas) — refatoração diferida para
  **Phase E.1**, não bloqueia v1.0 (builders visualmente coerentes).
- Workflow E2E integrado segue manual por cruzar 2 repositórios
  (ver `e2e-web-testing.md` §9.5).

### 5.2 Aplicação visual — Fases A–G (resumo histórico)

A aplicação da referência visual canônica (`docs/visual-reference/`) ao código
ocorreu em fases (A, B, B.1, C, C-P2, D, D.1, E, F, G, G.1, G.2, G.3),
concluídas e revisadas pela **Baseline Visual v1.0 Review de 2026-05-16**, que
**promoveu o Baseline Visual de v0.1 para v1.0**.

Esta seção é apenas um resumo: o diário detalhado fase a fase (escopo,
arquivos tocados e progresso de cada fase A–G.3) foi movido para o
[`CHANGELOG.md`](../CHANGELOG.md) como registro histórico — este documento é
**referência + ponteiros**, não diário (ver §5). O gate objetivo e auditável
da promoção vive em `docs/baseline-visual-v1-checklist.md`.

Resultado consolidado, em tempo passado:

- As Fases A–G.3 foram **concluídas e aplicadas**: tokens derivados da Base
  Visual, shell reestruturado, componentes (cards, badge, botão, inputs,
  modais, drawers), telas de catálogo, Runtime Monitor, builders, estados e
  feedback (`DelfosToast`, `DelfosSuccessState`) e o hardening de testes/E2E.
- A Baseline Visual v1.0 Review (2026-05-16) revisou as fases contra o gate de
  `docs/baseline-visual-v1-checklist.md` e contra `docs/visual-reference/delfos-app.html`
  e **aprovou a promoção a v1.0** — sem alteração de código de app (fase de
  revisão e documentação).
- Pendências aceitas (não bloqueiam a v1.0): refinamento premium fino,
  validação visual humana claro/escuro (canvas), toast/feedback E2E de
  navegador sem gatilho determinístico seguro, dialogs grandes dos builders
  (diferidos para **Phase E.1**), workflow E2E integrado mantido manual. Ver
  §5.1.

O Baseline Visual é **v1.0** desde 2026-05-16. O refinamento premium fino
segue como evolução pós-v1.0 via tokens — não reabre a v1.0. Próxima etapa
visual recomendada: **Phase E.1** (refatoração dos dialogs grandes dos
builders), sem impacto de contrato ou lógica. Login e white label do mockup
são referência futura — login depende de auth real (Fase 2, bloqueada).
