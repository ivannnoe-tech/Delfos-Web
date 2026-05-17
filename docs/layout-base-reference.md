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
- [x] Playwright smoke cobrindo shell e navegação (24/24) + integrado (12/12).
- [x] Flutter tests cobrindo os widgets principais (349 verde).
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

### 5.2 Plano de aplicação visual (Fases A-G)

Aplicação da referência visual canônica (`docs/visual-reference/`) ao código,
em fases. Cada fase e um PR proprio com revisao humana — alteracao profunda do
padrao visual e stop condition (`delfos-api/docs/agent-stop-conditions.md`).

| Fase | Conteudo | Arquivos provaveis | Risco |
|---|---|---|---|
| A — Tokens e tema | escala de shades de primary, token `purple`, fonte Inter, shadows | `lib/core/theme/tokens.dart`, `app_theme.dart` | Baixo (aditivo) |
| B — Shell | sidebar/topbar alinhados ao mockup | `lib/shared/layout/` | Medio |
| C — Componentes | card, botao, input, dialog, badge | `lib/shared/widgets/` | Medio |
| D — Telas de catalogo | densidade e espacamento fino | `lib/features/*/presentation/` | Medio |
| E — Builders | query, dashboard, report | `lib/features/data_catalog/`, `report_definitions/` | Medio |
| F — Estados e feedback | `DelfosToast`, estado de sucesso dedicado | `lib/shared/widgets/delfos_states*` | Medio |
| G — Testes visuais/E2E | revalidar smoke + tema claro/escuro | `e2e/`, `test/` | Baixo |

Progresso de aplicacao:

- **Fase A — Tokens e tema:** iniciada (tokens derivados da Base Visual).
- **Fase B — Shell:** aplicada. Shell reestruturado para a grade da Base
  Visual (sidebar full-height a esquerda, topbar sobre o conteudo); estados
  `selected`/`hover`/`focus` da sidebar alinhados ao mockup (`--primary-50`,
  `--surface-muted`) via token semantico `DelfosShellColors`. A reestruturacao
  do shell foi autorizada por validacao humana explicita (stop-condition §12).
- **Fase B.1 — Paridade visual do shell:** aplicada. `themeMode` padrao
  fixado em `light` (o mock canonico e light/clean; o dark continua
  suportado). Topbar com breadcrumbs, busca visual, tenant/environment pill e
  acao de notificacao (foundation-safe). Sidebar com `user-card` de rodape
  (sessao local). Tela de validacao: `/catalog/datasets`.
- **Fase C — Componentes:** aplicada (Prioridade 1). Cards/badge/botão
  alinhados à Base Visual: superfícies planas com borda hairline (sem sombra
  em repouso), badge com fundo tonal sólido (`--*-bg`), card com divisor
  cabeçalho/corpo, fill primário escurece para `--primary-700` em hover.
  Continuação: `CatalogBadge` com fundo tonal sólido (pill), `CatalogFilterChips`
  com estado ativo `--primary-50`/borda primary, `CatalogEntityCard` com hover
  (borda primary + sombra leve), `CatalogDetailPanel` plano, `DelfosIconButton`
  criado (`.icon-btn`).
- **Fase C-P2 — Componentes (Prioridade 2):** aplicada. Componentes de
  formulário e estados alinhados à Base Visual: `DelfosInput` e `DelfosSelect`
  criados (label em negrito, fill `--surface-muted`, borda hairline, foco
  primary, helper/error abaixo); `CatalogSearchField` reestilizado para o
  padrão `.search` (pill 36px em `--surface-muted`, borda transparente que
  fica primary no foco, ícone de busca e ação de limpar); `DelfosModal` e
  `DelfosDrawer` criados reutilizando o tratamento de superfície de
  `.card`/`.drawer` (superfície base, borda hairline, head/body/foot, scroll
  seguro); os 5 estados de `delfos_states.dart` reestilizados com chip de
  ícone tonal, card com borda limpa, texto hierárquico e ação alinhada.
- **Fase D — Telas de catalogo:** aplicada (parcial). As 7 telas de catalogo
  (Fontes, Credenciais, De-Para, Datasets, Queries, Dashboards, Relatorios)
  alinhadas ao `.entity-row`/`.detail-panel` da Base Visual via melhoria dos
  componentes compartilhados: `CatalogEntityCard` ganhou `leadingIcon`/
  `leadingTone` (chip tonal `CatalogIconWrap`, `.icon-wrap`), `keyMono` (linha
  de chave em fonte mono, `.key-mono`) e `metaItems` (linha de metadados inline
  separada por `·`, `.meta-line`), com densidade vertical reduzida;
  `CatalogDetailPanel` ganhou `leadingIcon`/`leadingTone` e `keyMono` (pill mono
  no cabecalho). `Execucoes` (`features/runtime`) foi apenas analisada e
  **diferida** para uma proxima fase (D.1) — o alinhamento exigiria refatoracao
  maior. Sem mudanca de contrato, rota, provider ou logica.
- **Fase D.1 — Execucoes / Runtime Monitor:** aplicada. A area de Execucoes
  (`features/runtime`) foi alinhada a Base Visual de forma consistente com as
  telas de catalogo da Fase D, sem mudanca de comportamento, contrato, rota,
  provider, repository ou logica. Lista de execucoes migrada do strip de
  `metrics` para o padrao `.entity-row` (icon-wrap tonal por status, chave mono
  `id · kind`, meta-line inline com referencia/ator/modo, badge de status e
  acao trailing consistente). Painel de detalhe ganhou `leadingIcon`/`keyMono`
  no cabecalho. Timeline reinterpretada para o padrao `.rt-timeline`: stepper
  limpo com marcador tonal em anel, linha conectora hairline, chip mono de
  `event-type`, horario, mensagem, linha `by` (ator/role) e meta-chips de
  transicao de status; metadata sanitizada permanece em bloco compacto. Aviso
  de foundation unificado num componente local tonal (`info`), eliminando tres
  blocos duplicados. Filtro de event type migrado para `DelfosSelect`. Dados
  sensiveis continuam sanitizados — nenhum segredo, token, admin key ou
  connection string e renderizado.
- **Fase E — Builders:** aplicada (total). Os quatro builders (Query
  Definition, Dashboard Definition, Widget e Report Definition) foram
  alinhados a Base Visual sem mudanca de comportamento, contrato, validacao,
  payload, rota, provider, repository ou logica. O shell de cada formulario
  migrou de `AlertDialog` para `DelfosModal` (cabecalho `head` com titulo +
  subtitulo + acao de fechar, corpo `body` com scroll seguro, rodape `foot`
  com acoes alinhadas a direita sobre superficie `--surface-muted`). Os blocos
  de secao (`_QueryDefinitionFormBlock`, `DashboardDefinitionFormBlock`,
  `_FormBlock`) passaram a usar a estrutura `.card`/`.card-head`/`.card-body`
  da referencia: superficie com borda hairline, cabecalho dividido com titulo
  e sub linha. Os avisos/resumos inline (`QueryDefinitionSummaryBox`,
  `DashboardDefinitionSummaryBox`, `ReportDefinitionScopeNotice`) adotaram o
  padrao `.demo-notice` (fundo tonal, borda hairline, faixa de acento a
  esquerda e icone tonal). Os cards de item repetivel de secao/widget
  (`DashboardDefinitionEditorCard`) adotaram o padrao `.builder-slot.has-items`
  (cabecalho compacto com rotulo uppercase e acao destrutiva distinta). O
  preview do Widget Builder (`DashboardDefinitionWidgetPreview`) foi
  reinterpretado para o padrao `.preview-stage`: estagio em superficie muted
  com label-row `PREVIEW` e o preview visual numa superficie interna. Dados
  sensiveis permanecem sanitizados — nenhum segredo, token, admin key ou
  connection string e renderizado.
- **Fase F — Estados e feedback:** aplicada. `DelfosToast` consolidado como
  toast/snackbar padrão alinhado à linguagem `.demo-notice` da referência
  canônica: card de superfície clara, borda hairline, faixa de acento à
  esquerda, ícone tonal, título opcional, mensagem, ação inline opcional e
  botão de fechar; tons `success`/`info`/`warning`/`danger`; API auxiliar
  `showSuccess`/`showError`/`showInfo`/`showWarning`; seguro em tema claro e
  escuro; duração padrão segura. `DelfosSuccessState` consolidado como o 6º
  estado compartilhado oficial (`success`), reutilizando o `_StateContainer`
  comum dos demais estados — card limpo, chip de ícone tonal, título,
  descrição objetiva e ação opcional. Os 6 estados de `delfos_states.dart`
  permanecem harmonizados sob o mesmo container (layout, espaçamento, raio,
  chip e tipografia consistentes). O `SnackBar` genérico foi substituído por
  `DelfosToast.showError` nas telas de catálogo (Conexões, Credenciais,
  De-Para, Queries, Dashboards, Relatórios) e no Runtime Monitor (Execuções e
  timeline) — apenas a apresentação visual do feedback de erro mudou, sem
  alteração de comportamento, contrato, rota, provider, repository, payload
  ou regra de sucesso/erro. Feedback continua sanitizado — nenhum segredo,
  token, admin key ou connection string é renderizado.
- **Fase G — Testes visuais/E2E:** aplicada (hardening defensivo, sem
  refatoracao). A base visual aplicada foi endurecida em tres frentes:
  - **Cobertura E2E ampliada.** Novo spec de smoke `e2e/tests/visual-base.spec.ts`
    (boot limpo do shell, presenca da chrome da topbar, sobrevivencia do shell
    numa rota de catalogo sem vazar segredo). O smoke integrado
    (`e2e/integrated/integrated-smoke.spec.ts`) ganhou um caso de corpo
    coerente da tela de catalogo (entity-row OU estado canonico, sem assertar
    linha de seed). Assercoes mantidas em texto semantico estavel — nao
    pixel-perfect, sem dependencia de animacao.
  - **Revalidacao claro/escuro.** Testes de widget dark-theme adicionados onde
    faltava: `DelfosModal`, `DelfosSidebar`, `CatalogEntityCard`,
    `CatalogDetailPanel` e o item de timeline do Runtime Monitor. Os demais
    (`DelfosToast`, `DelfosDrawer`, `DelfosInput`, `DelfosSelect`,
    `CatalogIconWrap`, `CatalogSearchField`, estados canonicos) ja possuiam
    cobertura dark e foram confirmados.
  - **Acessibilidade/foco — correcoes pequenas e seguras.** Itens da
    `DelfosSidebar` agora expoem `Semantics(button + selected)` (rota ativa
    anunciada para tecnologia assistiva, mesmo com o canvas). A acao de limpar
    do `CatalogSearchField` virou botao acessivel (`Semantics(button)` +
    `Tooltip`, alcancavel por foco/leitor de tela). Sem refatoracao ampla de
    a11y.
  - **Limitacoes conhecidas / Fase G.1.** O tema claro/escuro do shell vive em
    canvas (Flutter Web); a confirmacao visual de claro/escuro permanece um
    check humano — o E2E nao amostra pixel. Topbar (`_NotificationBell`,
    `_TenantPill`) sao decorativos foundation-safe e mantem apenas
    `Semantics(label)` (correto, nao sao botoes). Cobertura E2E de abrir
    builder/modal e de toast de feedback nao foi adicionada: depende de dado
    vivo + jornada e seria fragil no smoke — registrada para G.1.
- **Fase G.1 — Acessibilidade/foco + feedback (cobertura):** aplicada
  (hardening defensivo, sem redesign, sem nova feature, sem mudanca de regra
  de negocio). Frentes:
  - **Semantica de overlays.** `DelfosModal` e `DelfosDrawer` agora expoem o
    titulo como cabecalho acessivel (`Semantics(header: true)`), para
    tecnologia assistiva anunciar a finalidade do overlay. O botao de fechar
    de modal/drawer/toast ja era um `IconButton` com `tooltip: 'Fechar'`
    (botao nomeado) — confirmado. `DelfosToast` virou live region
    (`Semantics(liveRegion: true)`), para feedback transitorio ser anunciado
    sem roubar foco; a faixa de acento decorativa do toast foi tirada da
    arvore de semantica (`ExcludeSemantics`) para nao virar ruido. Sem
    mudanca de API publica.
  - **Cobertura E2E builder/modal.** Novo `e2e/integrated/builder-modal-smoke.spec.ts`:
    abre o builder de Query, confirma o shell do modal (titulo + acoes),
    fecha sem salvar e confirma a tela funcional — abrir/fechar apenas. Novo
    helper `clickSemanticByText` centralizado em `e2e/support/flutter.ts`.
    Depende de API viva com dado; com CORS bloqueando o ambiente local o
    teste faz `skip` (nao falha) — ver `docs/e2e-web-testing.md` §9.3.
  - **Toast/feedback E2E — pendencia.** Nao ha gatilho deterministico nao
    fragil de toast nos smokes de navegador; registrado como pendencia (ver
    §9.4). Cobertura de feedback deterministica reforcada em `flutter test`:
    `query_definition_builder_test.dart` ganhou a jornada builder -> submit
    -> toast de erro sanitizado -> fechar, com scan de padroes proibidos; e
    um caso de abrir/fechar o modal sem salvar.
  - **Anti-segredo.** `FORBIDDEN_PATTERNS` (`e2e/support/sensitive.ts`)
    reforcado: `DELFOS_ADMIN_KEY`, `sqlserver://`, atribuicao de
    `secret`/`token`, marcador `decrypted`. Testes de widget de overlay
    ganharam assercoes anti-segredo equivalentes.
  - **Limitacoes / criterios para Baseline Visual v1.0 Review.** Baseline
    Visual permanece **v0.1** — G.1 nao promove a v1.0. Pendencias antes de
    um Baseline Visual v1.0 Review: (1) toast/feedback E2E de navegador
    deterministico (depende de gatilho seguro); (2) builder/modal E2E
    efetivamente exercitado (depende de CORS no `delfos-api`); (3)
    confirmacao visual claro/escuro ainda manual (canvas); (4) acabamento
    premium de tipografia/espacamento/micro-interacoes ainda nao aplicado.
    Promover a v1.0 so apos esses itens e validacao humana explicita.
- **Fase G.2 — Desbloqueio do E2E integrado:** aplicada (somente CORS e codigo
  de E2E, sem refatoracao). A causa raiz era configuracao de CORS no
  `delfos-api`: o servidor estatico do E2E integrado serve o build em
  `http://127.0.0.1:4174`, origem ausente da whitelist `CORS_ORIGIN` (e
  `localhost` nao equivale a `127.0.0.1`). A Fase G.2 adicionou
  `http://127.0.0.1:4174` e `http://localhost:4174` a whitelist exata de CORS
  (sem coringa, producao inalterada). Com o catalogo carregando de forma
  deterministica, o `test.skip` condicional de `builder-modal-smoke.spec.ts`
  foi **removido** — a acao "Nova query" passou a ser assercao obrigatoria. O
  toast/feedback E2E de navegador segue pendencia honesta: submit invalido do
  builder so dispara validacao inline, nao toast (ver §9.4 de
  `e2e-web-testing.md`). Pendencia (2) do criterio Baseline Visual v1.0 acima
  fica resolvida; (1), (3) e (4) permanecem.
- **Fase G.3 — Estabilizacao do workflow integrado + preparo do gate v1.0:**
  aplicada (somente documentacao e checklist; sem mudanca de codigo de app,
  contrato, rota, provider, repository, logica, auth ou design system). Frentes:
  - **Documentacao do E2E integrado estabilizada.** `docs/e2e-web-testing.md`
    deixou de afirmar que o integrado "nao roda no CI" (havia um workflow
    `workflow_dispatch`); agora documenta as duas formas de execucao (local e
    workflow manual), o resultado esperado **12/12 sem skip**, as origens CORS
    exatas, e que nao usa secret real nem connector real. Nova §9.5 com runbook
    do workflow manual e criterios de promocao a check automatico.
  - **Workflow integrado mantido manual**, com hardening de prontidao:
    `web-e2e-integrated.yml` ganhou `timeout-minutes` e `concurrency` (sem
    mudar o gatilho `workflow_dispatch`, sem `continue-on-error`, sem secret
    real, sem dependencia nova). Promocao a `pull_request`/`push` **nao** feita:
    o job cruza dois repositorios e um PR de `delfos-web` nao deve depender do
    estado do `main` do `delfos-api` — analise e criterios em §9.5.
  - **Toast/feedback E2E** reavaliado pela terceira vez (G.1, G.2, G.3): segue
    sem gatilho seguro, deterministico e nao fragil em navegador. Pendencia
    **formalmente aceita** e documentada (§9.4); cobertura deterministica
    permanece em `flutter test`. Nenhuma gambiarra introduzida.
  - **Gate v1.0 preparado.** Novo `docs/baseline-visual-v1-checklist.md` com o
    checklist objetivo do futuro Baseline Visual v1.0 Review. Baseline Visual
    **permanece v0.1** — G.3 **nao** promove a v1.0; apenas prepara o gate.

- **Baseline Visual v1.0 Review:** concluida em **2026-05-16**. As Fases A–G
  (incluindo G.1/G.2/G.3) foram revisadas contra o gate de
  `docs/baseline-visual-v1-checklist.md` e contra a referencia canonica
  `docs/visual-reference/delfos-app.html`. Resultado: gate aprovado — tokens
  com match exato da referencia, zero cor hardcoded em `features/`, zero tela
  freestyle, shell/catalogo/runtime/builders/estados/toast/modais coerentes,
  `flutter analyze`/`flutter test`/`e2e:web`/`e2e:web:integrated` verdes. O
  Baseline Visual foi **promovido de v0.1 para v1.0**. Sem alteracao de codigo
  de app — fase de revisao e documentacao. Pendencias aceitas registradas em
  §5.1.

Validacao por fase: `flutter analyze`, `flutter test`, `npm run e2e:web` e
validacao visual humana de tema claro/escuro. Login e white label do mockup
sao referencia futura — login depende de auth real (Fase 2, bloqueada).

O Baseline Visual e **v1.0** desde 2026-05-16. O refinamento premium fino
segue como evolucao pos-v1.0 via tokens — nao reabre a v1.0. Proxima etapa
visual recomendada: **Phase E.1** (refatoracao dos dialogs grandes dos
builders), sem impacto de contrato ou logica.
