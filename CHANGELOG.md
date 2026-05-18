# Changelog — delfos-web

Todas as mudanças relevantes deste repositório devem ser registradas aqui.

O formato segue a ideia do Keep a Changelog e usa versionamento semântico quando o projeto passar a ter releases formais.

## [Unreleased]

> **Marco de estabilização da foundation (2026-05-16).** Foundation estabilizada
> com documentação agent-ready, testes reforçados e camadas de E2E smoke.
>
> **Contagem de testes — fonte única de verdade deste repositório.** Os demais
> documentos (`docs/baseline-visual-v1-checklist.md`,
> `docs/layout-base-reference.md`, `docs/e2e-web-testing.md`) devem **citar
> este changelog**, não repetir números próprios.
>
> Números atuais do `delfos-web`:
>
> - **376** testes Flutter (`flutter test`) — verdes.
> - **24** testes E2E de navegador Playwright na suíte estática `e2e:web`
>   (`playwright.config.ts`).
> - **12** testes E2E na suíte integrada `e2e:web:integrated`
>   (`playwright.integrated.config.ts`).
>
> O E2E de Web (estático e integrado) permanece em jobs/workflows **separados
> e opcionais**. A execução real de conectores permanece **bloqueada** e
> ADR-0021/ADR-0022 (em `delfos-api`) permanecem `Proposed`.

### Added

- Documentação inicial de governança do repositório.
- Skills de repositório para orientar agentes de IA/Codex.
- Templates de issue e pull request.
- `docs/layout-base-reference.md`: layout base documentado como referência
  visual do produto, com a camada de governança agent-ready definindo que
  telas novas/alteradas seguem o layout base e que telas freestyle exigem
  validação humana.
- Camada de E2E smoke de navegador com Playwright (Chromium): suíte estática
  `e2e:web` que roda contra um build estático servido localmente, cobrindo
  boot, navegação, segurança visual, runtime foundation, base visual e estado
  de erro seguro. Separada de `flutter test`, sem produção e sem secrets
  reais. Inclui workflow opcional `.github/workflows/web-e2e.yml` e
  `docs/e2e-web-testing.md`.
- Suíte E2E integrada `e2e:web:integrated` (API + Web) com smoke de boot,
  rotas, runtime e abertura/fechamento de builder/modal.
- **Execution Phase — UX foundation premium (declarativa, metadata-only).**
  Conjunto de fases de evolução de UX concluídas sobre o Baseline Visual v1.0,
  todas Phase 1 safe: sem runtime real, execução real, SQL runtime, connector
  dispatch, decrypt, IA real ou template engine real. ADR-0021/ADR-0022
  permanecem `Proposed`. Checkpoint consolidado:
  `docs/web-execution-phase-checkpoint.md`.
  - Design System Consolidation — primitivas, skeletons e tokens consolidados.
  - Dashboard Builder Evolution — builder em drawer com abas.
  - Semantic Analytics / Query Builder — builder semântico declarativo.
  - Semantic Foundation UX — `lib/shared/widgets/semantic/` (governança,
    qualidade semântica, lineage declarativa, badges).
  - Catalog Experience — Catalog Hub com health summary governado.
  - Explainability UX — `lib/shared/widgets/explainability/` (trust checklist,
    review readiness, risco semântico, relacionamentos).
  - Template UX — `lib/features/templates/` + `lib/shared/widgets/template/`
    (readiness, preview, badges, domínio, blocos reutilizáveis); seções
    compostas nos detail panels.
  - Premium States — `lib/shared/widgets/states/` (premium empty,
    filtered-empty, phase-safe notice, future-ready, onboarding hint, catalog
    skeleton, permission explanation, inline loader).
  - Theme toggle light/dark via `themeModeProvider` + botão no topbar.

- **Semantic Layer Foundation — feature `semantic_models` (declarativa,
  metadata-only).** Camada semântica declarativa: catálogo de modelos
  semânticos (measures, dimensions, glossário, governança e qualidade), com
  página de catálogo, detail panel, form drawer de model shell e rota
  `/catalog/semantic-models`. Consome o módulo `semantic-models` do
  `delfos-api`. Sem semantic engine real, SQL, query, IA ou execução —
  Phase 1 safe. Governado pela ADR-0034.

- **Semantic Models Builder — editor aninhado declarativo (declarativo,
  metadata-only).** Editor interativo de measures, dimensions e glossário
  diretamente no form drawer de 5 abas (Identidade, Measures, Dimensões,
  Glossário, Governança). Cards de item editáveis com validação de
  chave/unicidade, enums selecionáveis e estados vazios por seção. Seed de
  desenvolvimento inclui o modelo demo `commercial_demo` (dados fictícios).
  Sem semantic engine real, SQL, query, IA ou execução — Phase 1 safe.
  ADR-0021/ADR-0022 permanecem `Proposed`. Contagem canônica de testes
  Flutter: **376**.

### Changed

- Maintenance Checkpoint: `report_definition_detail_panel`,
  `query_definition_form_drawer` e `dashboard_definition_form_drawer` quebrados
  em sub-widgets de seção/aba — todos abaixo de 450 linhas, nenhum arquivo
  acima de 600. Overflow de ~13px no header da sidebar colapsada corrigido.
- Visual QA Checkpoint: varredura visual light/dark das telas de catálogo,
  builders, sidebar (expandida/colapsada) e premium states — sem overflow,
  contraste aprovado nos dois temas.

### Fixed

- N/A

### Security

- N/A

## Aplicação visual — Fases A–G.3 (registro histórico)

> Registro histórico das Fases A–G.3 de aplicação da referência visual
> canônica (`docs/visual-reference/`) ao código. Esse diário foi movido de
> `docs/layout-base-reference.md` §5.2 para cá — o documento de referência
> ficou como **referência + ponteiros**, não diário. Todas as fases abaixo
> foram revisadas e aprovadas pela **Baseline Visual v1.0 Review de
> 2026-05-16**, que promoveu o Baseline Visual de v0.1 para v1.0.

A aplicação ocorreu em fases; cada fase foi um PR próprio com revisão humana —
alteração profunda do padrão visual é stop condition
(`delfos-api/docs/agent-stop-conditions.md`).

| Fase | Conteúdo | Arquivos prováveis | Risco |
|---|---|---|---|
| A — Tokens e tema | escala de shades de primary, token `purple`, fonte Inter, shadows | `lib/core/theme/tokens.dart`, `app_theme.dart` | Baixo (aditivo) |
| B — Shell | sidebar/topbar alinhados ao mockup | `lib/shared/layout/` | Médio |
| C — Componentes | card, botão, input, dialog, badge | `lib/shared/widgets/` | Médio |
| D — Telas de catálogo | densidade e espaçamento fino | `lib/features/*/presentation/` | Médio |
| E — Builders | query, dashboard, report | `lib/features/data_catalog/`, `report_definitions/` | Médio |
| F — Estados e feedback | `DelfosToast`, estado de sucesso dedicado | `lib/shared/widgets/delfos_states*` | Médio |
| G — Testes visuais/E2E | revalidar smoke + tema claro/escuro | `e2e/`, `test/` | Baixo |

Progresso aplicado (todas as fases concluídas):

- **Fase A — Tokens e tema:** aplicada (tokens derivados da Base Visual).
- **Fase B — Shell:** aplicada. Shell reestruturado para a grade da Base
  Visual (sidebar full-height à esquerda, topbar sobre o conteúdo); estados
  `selected`/`hover`/`focus` da sidebar alinhados ao mockup (`--primary-50`,
  `--surface-muted`) via token semântico `DelfosShellColors`. A reestruturação
  do shell foi autorizada por validação humana explícita (stop-condition §12).
- **Fase B.1 — Paridade visual do shell:** aplicada. `themeMode` padrão
  fixado em `light` (o mock canônico é light/clean; o dark continua
  suportado). Topbar com breadcrumbs, busca visual, tenant/environment pill e
  ação de notificação (foundation-safe). Sidebar com `user-card` de rodapé
  (sessão local). Tela de validação: `/catalog/datasets`.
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
- **Fase D — Telas de catálogo:** aplicada. As 7 telas de catálogo
  (Fontes, Credenciais, De-Para, Datasets, Queries, Dashboards, Relatórios)
  alinhadas ao `.entity-row`/`.detail-panel` da Base Visual via melhoria dos
  componentes compartilhados: `CatalogEntityCard` ganhou `leadingIcon`/
  `leadingTone` (chip tonal `CatalogIconWrap`, `.icon-wrap`), `keyMono` (linha
  de chave em fonte mono, `.key-mono`) e `metaItems` (linha de metadados inline
  separada por `·`, `.meta-line`), com densidade vertical reduzida;
  `CatalogDetailPanel` ganhou `leadingIcon`/`leadingTone` e `keyMono` (pill mono
  no cabeçalho). `Execuções` (`features/runtime`) foi diferida para a Fase D.1.
  Sem mudança de contrato, rota, provider ou lógica.
- **Fase D.1 — Execuções / Runtime Monitor:** aplicada. A área de Execuções
  (`features/runtime`) foi alinhada à Base Visual de forma consistente com as
  telas de catálogo da Fase D, sem mudança de comportamento, contrato, rota,
  provider, repository ou lógica. Lista de execuções migrada do strip de
  `metrics` para o padrão `.entity-row` (icon-wrap tonal por status, chave mono
  `id · kind`, meta-line inline com referência/ator/modo, badge de status e
  ação trailing consistente). Painel de detalhe ganhou `leadingIcon`/`keyMono`
  no cabeçalho. Timeline reinterpretada para o padrão `.rt-timeline`: stepper
  limpo com marcador tonal em anel, linha conectora hairline, chip mono de
  `event-type`, horário, mensagem, linha `by` (ator/role) e meta-chips de
  transição de status; metadata sanitizada permanece em bloco compacto. Aviso
  de foundation unificado num componente local tonal (`info`), eliminando três
  blocos duplicados. Filtro de event type migrado para `DelfosSelect`. Dados
  sensíveis continuam sanitizados — nenhum segredo, token, admin key ou
  connection string é renderizado.
- **Fase E — Builders:** aplicada (total). Os quatro builders (Query
  Definition, Dashboard Definition, Widget e Report Definition) foram
  alinhados à Base Visual sem mudança de comportamento, contrato, validação,
  payload, rota, provider, repository ou lógica. O shell de cada formulário
  migrou de `AlertDialog` para `DelfosModal` (cabeçalho `head` com título +
  subtítulo + ação de fechar, corpo `body` com scroll seguro, rodapé `foot`
  com ações alinhadas à direita sobre superfície `--surface-muted`). Os blocos
  de seção (`_QueryDefinitionFormBlock`, `DashboardDefinitionFormBlock`,
  `_FormBlock`) passaram a usar a estrutura `.card`/`.card-head`/`.card-body`
  da referência: superfície com borda hairline, cabeçalho dividido com título
  e sub linha. Os avisos/resumos inline (`QueryDefinitionSummaryBox`,
  `DashboardDefinitionSummaryBox`, `ReportDefinitionScopeNotice`) adotaram o
  padrão `.demo-notice` (fundo tonal, borda hairline, faixa de acento à
  esquerda e ícone tonal). Os cards de item repetível de seção/widget
  (`DashboardDefinitionEditorCard`) adotaram o padrão `.builder-slot.has-items`
  (cabeçalho compacto com rótulo uppercase e ação destrutiva distinta). O
  preview do Widget Builder (`DashboardDefinitionWidgetPreview`) foi
  reinterpretado para o padrão `.preview-stage`: estágio em superfície muted
  com label-row `PREVIEW` e o preview visual numa superfície interna. Dados
  sensíveis permanecem sanitizados — nenhum segredo, token, admin key ou
  connection string é renderizado.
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
  refatoração). A base visual aplicada foi endurecida em três frentes:
  - **Cobertura E2E ampliada.** Novo spec de smoke `e2e/tests/visual-base.spec.ts`
    (boot limpo do shell, presença da chrome da topbar, sobrevivência do shell
    numa rota de catálogo sem vazar segredo). O smoke integrado
    (`e2e/integrated/integrated-smoke.spec.ts`) ganhou um caso de corpo
    coerente da tela de catálogo (entity-row OU estado canônico, sem assertar
    linha de seed). Asserções mantidas em texto semântico estável — não
    pixel-perfect, sem dependência de animação.
  - **Revalidação claro/escuro.** Testes de widget dark-theme adicionados onde
    faltava: `DelfosModal`, `DelfosSidebar`, `CatalogEntityCard`,
    `CatalogDetailPanel` e o item de timeline do Runtime Monitor. Os demais
    (`DelfosToast`, `DelfosDrawer`, `DelfosInput`, `DelfosSelect`,
    `CatalogIconWrap`, `CatalogSearchField`, estados canônicos) já possuíam
    cobertura dark e foram confirmados.
  - **Acessibilidade/foco — correções pequenas e seguras.** Itens da
    `DelfosSidebar` agora expõem `Semantics(button + selected)` (rota ativa
    anunciada para tecnologia assistiva, mesmo com o canvas). A ação de limpar
    do `CatalogSearchField` virou botão acessível (`Semantics(button)` +
    `Tooltip`, alcançável por foco/leitor de tela). Sem refatoração ampla de
    a11y.
- **Fase G.1 — Acessibilidade/foco + feedback (cobertura):** aplicada
  (hardening defensivo, sem redesign, sem nova feature, sem mudança de regra
  de negócio). Frentes:
  - **Semântica de overlays.** `DelfosModal` e `DelfosDrawer` agora expõem o
    título como cabeçalho acessível (`Semantics(header: true)`), para
    tecnologia assistiva anunciar a finalidade do overlay. O botão de fechar
    de modal/drawer/toast já era um `IconButton` com `tooltip: 'Fechar'`
    (botão nomeado). `DelfosToast` virou live region
    (`Semantics(liveRegion: true)`), para feedback transitório ser anunciado
    sem roubar foco; a faixa de acento decorativa do toast foi tirada da
    árvore de semântica (`ExcludeSemantics`). Sem mudança de API pública.
  - **Cobertura E2E builder/modal.** Novo `e2e/integrated/builder-modal-smoke.spec.ts`:
    abre o builder de Query, confirma o shell do modal (título + ações),
    fecha sem salvar e confirma a tela funcional. Novo helper
    `clickSemanticByText` centralizado em `e2e/support/flutter.ts`.
  - **Toast/feedback E2E.** Cobertura de feedback determinística reforçada em
    `flutter test`: `query_definition_builder_test.dart` ganhou a jornada
    builder → submit → toast de erro sanitizado → fechar, com scan de padrões
    proibidos; e um caso de abrir/fechar o modal sem salvar.
  - **Anti-segredo.** `FORBIDDEN_PATTERNS` (`e2e/support/sensitive.ts`)
    reforçado: `DELFOS_ADMIN_KEY`, `sqlserver://`, atribuição de
    `secret`/`token`, marcador `decrypted`. Testes de widget de overlay
    ganharam asserções anti-segredo equivalentes.
- **Fase G.2 — Desbloqueio do E2E integrado:** aplicada (somente CORS e código
  de E2E, sem refatoração). A causa raiz era configuração de CORS no
  `delfos-api`: o servidor estático do E2E integrado serve o build em
  `http://127.0.0.1:4174`, origem ausente da whitelist `CORS_ORIGIN`. A Fase
  G.2 adicionou `http://127.0.0.1:4174` e `http://localhost:4174` à whitelist
  exata de CORS (sem coringa, produção inalterada). Com o catálogo carregando
  de forma determinística, o `test.skip` condicional de
  `builder-modal-smoke.spec.ts` foi removido — a ação "Nova query" passou a
  ser asserção obrigatória.
- **Fase G.3 — Estabilização do workflow integrado + preparo do gate v1.0:**
  aplicada (somente documentação e checklist; sem mudança de código de app).
  `docs/e2e-web-testing.md` passou a documentar as duas formas de execução do
  E2E integrado (local e workflow manual), o resultado esperado, as origens
  CORS exatas e a §9.5 com runbook. `web-e2e-integrated.yml` ganhou
  `timeout-minutes` e `concurrency`, mantido manual (`workflow_dispatch`).
  Novo `docs/baseline-visual-v1-checklist.md` com o gate objetivo do Baseline
  Visual v1.0 Review.
- **Baseline Visual v1.0 Review (2026-05-16):** concluída. As Fases A–G
  (incluindo G.1/G.2/G.3) foram revisadas contra o gate de
  `docs/baseline-visual-v1-checklist.md` e contra a referência canônica
  `docs/visual-reference/delfos-app.html`. Resultado: gate aprovado — tokens
  com match exato da referência, zero cor hardcoded em `features/`, zero tela
  freestyle, shell/catálogo/runtime/builders/estados/toast/modais coerentes,
  `flutter analyze`/`flutter test`/`e2e:web`/`e2e:web:integrated` verdes. O
  Baseline Visual foi **promovido de v0.1 para v1.0**. Sem alteração de código
  de app — fase de revisão e documentação.

## [0.1.0] - 2026-05-15

> Marco inicial honesto da foundation Flutter Web. Entradas anteriores a este
> marco não foram rastreadas em detalhe; a partir daqui o changelog passa a
> registrar entregas relevantes.

### Added

- `api_status`: healthcheck da API via `/health`.
- `data_catalog`: telas de catálogo para datasets, query-definitions e dashboard-definitions, com listagem, busca, filtro e paineis de detalhe declarativos.
- `report_definitions`: tela de catálogo de report-definitions.
- Builders declarativos para query, dashboard e report (composição declarativa, sem execução real).
- `runtime`: Runtime Monitor Foundation com requisições de execução, dry-run e demo-execute (execução de conector real permanece proibida).
- `connections`, `credentials`, `field_mappings`: telas de catálogo para conexões, credenciais e mapeamentos De-Para.
- Design System inicial em `lib/shared/widgets/` (botão, card, badge e estados de tela) e componentes de catálogo.

## Como manter

Use `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed` e `Security`. Não registre secrets, nomes de clientes sem autorização ou payloads reais.
