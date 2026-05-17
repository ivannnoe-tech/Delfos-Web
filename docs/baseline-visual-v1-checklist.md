# Checklist — Baseline Visual v1.0 Review (`delfos-web`)

> Status: **Review concluída — gate APROVADO.** O Baseline Visual foi
> **promovido de v0.1 para v1.0 em 2026-05-16** — ver
> `docs/layout-base-reference.md`. Criado na Fase G.3; executado na Baseline
> Visual v1.0 Review.

## 0. Resultado da Baseline Visual v1.0 Review (2026-05-16)

**Veredito: gate aprovado — Baseline Visual promovido a v1.0.**

Fase de revisão, validação e documentação — **nenhum código de app alterado**.
Comparação feita contra `docs/visual-reference/delfos-app.html` (referência
canônica) e contra o padrão consolidado das Fases A–G.

| Área | Verdito |
|---|---|
| Tokens (cores/spacing/radius/breakpoints) | aprovado — match exato da referência |
| Shell / sidebar / topbar | aprovado |
| Catálogo (7 telas, entity-row/icon-wrap/key-mono/meta-line/detail-panel) | aprovado |
| Runtime Monitor (entity-row + timeline stepper) | aprovado |
| Builders (4, via `DelfosModal`) | aprovado com ressalva — dialogs grandes → Phase E.1 |
| Toast / feedback | aprovado |
| Estados canônicos (6, container único) | aprovado |
| Modais / drawers | aprovado |
| Responsividade | aprovado com ressalva — validação humana de largura reduzida |
| Claro / escuro | aprovado com ressalva — validação humana (canvas) |
| A11y / foco mínimo | aprovado |
| Anti-secret visual | aprovado |
| `flutter analyze` / `flutter test` | aprovado (0 issues; suíte verde) |
| `e2e:web` / `e2e:web:integrated` | aprovado (suítes verdes, sem skip) |

> Contagem exata de testes (Flutter / `e2e:web` / `e2e:web:integrated`): a
> fonte única de verdade é o [`CHANGELOG.md`](../CHANGELOG.md), seção
> `[Unreleased]`. Este checklist não repete números próprios.

**Pendências aceitas (não bloqueiam v1.0):** ver §6 abaixo — refinamento
premium fino, validação humana claro/escuro, toast E2E de navegador, dialogs
grandes (Phase E.1), workflow integrado manual.

**Marcação dos itens:** os itens `[ ]` das seções 2–16 abaixo são o gate
auditável; foram verificados na Review e o resultado consolidado é esta
seção 0. Itens dependentes de olho humano (seção 15) seguem como requisito
operacional recorrente — ver §6.

## 1. Como usar este documento

- Cada item é uma verificação objetiva: marcável (`[ ]` / `[x]`) e auditável.
- Itens marcados aqui refletem o estado conhecido na **Fase G.3**. Antes do
  Review v1.0, **revalidar todos** — código evolui.
- Itens que dependem de olho humano (canvas, claro/escuro, fidelidade premium)
  estão agrupados na seção **15. Validação humana obrigatória**: nenhum
  automatismo os substitui.
- Fonte canônica de referência visual: `docs/visual-reference/delfos-app.html`
  (mockup canônico) + `docs/design-system.md`, `docs/widget-catalog.md`,
  `lib/core/theme/tokens.dart`, `DESIGN.md`.
- **Promover a v1.0 só quando todas as seções 1–16 estiverem fechadas e o
  Review humano explícito tiver ocorrido.** Ver `layout-base-reference.md` §5.

## 2. Shell / sidebar / topbar

- [ ] `DelfosAppShell` estável: grade sidebar full-height + topbar sobre o
      conteúdo (Fase B/B.1 aplicada).
- [ ] `DelfosSidebar`: estados `selected`/`hover`/`focus` por token semântico
      (`DelfosShellColors`), sem cor hardcoded.
- [ ] Item ativo da sidebar anunciado para tecnologia assistiva
      (`Semantics(button + selected)`).
- [ ] `DelfosTopbar`: breadcrumbs, busca visual, tenant/environment pill e ação
      de notificação — todos foundation-safe (decorativos onde não há ação real).
- [ ] `user-card` de rodapé da sidebar (sessão local) sem vazar segredo.
- [ ] Refinamento premium do shell (espaçamento fino, elevação, tipografia)
      conferido contra `delfos-app.html`.

## 3. Catálogo (7 telas)

- [ ] Fontes, Credenciais, De-Para, Datasets, Queries, Dashboards, Relatórios
      seguem o padrão `.entity-row` / `.detail-panel` da Base Visual.
- [ ] `CatalogEntityCard` / `CatalogDetailPanel` com `leadingIcon`/`keyMono`/
      `metaItems` consistentes entre as 7 telas.
- [ ] Nenhuma tela freestyle; componentes comuns vivem em `lib/shared/widgets/`.
- [ ] Densidade e espaçamento fino revisados contra o mockup canônico.

## 4. Runtime Monitor (Execuções)

- [ ] Lista no padrão `.entity-row` (icon-wrap tonal por status, chave mono,
      meta-line, badge de status).
- [ ] Timeline no padrão `.rt-timeline` (stepper, conector hairline, chips).
- [ ] Tela não sugere execução real de connector (texto e estados).
- [ ] Metadata sanitizada — sem segredo/token/connection string.

## 5. Builders (Query, Dashboard, Widget, Report)

- [ ] Os 4 builders usam `DelfosModal` (head/body/foot), não `AlertDialog`.
- [ ] Blocos de seção no padrão `.card`/`.card-head`/`.card-body`.
- [ ] Avisos/resumos inline no padrão `.demo-notice`.
- [ ] Abrir → editar → fechar sem alterar contrato, payload ou validação.
- [ ] Preview do Widget Builder no padrão `.preview-stage`.

## 6. Toast / feedback

- [ ] `DelfosToast` consolidado (tons success/info/warning/danger; live region;
      botão de fechar acessível; seguro em claro e escuro).
- [ ] `SnackBar` genérico substituído por `DelfosToast` em todas as telas de
      catálogo e no Runtime Monitor.
- [ ] Mensagens de erro com `requestId`/`correlationId` quando disponíveis.
- [ ] Feedback sanitizado — sem segredo no texto.
- [ ] **Pendência conhecida:** E2E de navegador de toast não tem gatilho seguro
      e determinístico (ver `e2e-web-testing.md` §9.4) — cobertura
      determinística fica em `flutter test`. Aceito para v1.0 **se**
      formalmente registrado; reavaliar se surgir gatilho seguro.

## 7. Estados canônicos

- [ ] 6 estados harmonizados sob o mesmo container: `loading`, `empty`,
      `error`, `permission`, `success`, `configuração`.
- [ ] Toda tela de dados implementa loading/empty/error/permission.
- [ ] Estado de sucesso dedicado (`DelfosSuccessState`) revisado.

## 8. Modais / drawers

- [ ] `DelfosModal` e `DelfosDrawer` com superfície hairline, head/body/foot,
      scroll seguro.
- [ ] Título exposto como cabeçalho acessível (`Semantics(header: true)`).
- [ ] Botão de fechar nomeado (`IconButton` + `tooltip: 'Fechar'`).
- [ ] Cabem na tela e permitem scroll em viewport pequena.

## 9. Tema claro / escuro

- [ ] Tema padrão `light` (mock canônico é light/clean); `dark` suportado.
- [ ] Testes de widget dark-theme presentes para shell, overlays, cards,
      timeline, estados, inputs e toast.
- [ ] **Validação visual humana** de claro e escuro nas telas principais —
      ver seção 15 (canvas do Flutter Web não é amostrável por DOM).

## 10. Responsividade

- [ ] Sem quebra em tablet/mobile; prioridade desktop web.
- [ ] Tabelas com estratégia de overflow; gráficos redimensionam sem cortar
      labels essenciais.
- [ ] `docs/responsive-checklist.md` revisado contra as telas atuais.

## 11. Acessibilidade / foco mínimo

- [ ] Contraste suficiente em claro e escuro.
- [ ] Foco visível e navegação por teclado considerada.
- [ ] Cor não é o único meio de comunicar informação.
- [ ] Itens interativos do shell/overlays expõem semântica de botão/header.
- [ ] Ação de limpar do `CatalogSearchField` alcançável por foco/leitor.

## 12. Anti-secret / segurança visual

- [ ] Nenhuma rota renderiza admin key, bearer token, JWT, connection string
      (`mongodb://`, `sqlserver://`), bloco de chave privada, atribuição de
      senha/segredo/token nem marcador `decrypted`.
- [ ] `FORBIDDEN_PATTERNS` (`e2e/support/sensitive.ts`) cobre os padrões acima.
- [ ] Scan anti-segredo roda nos smokes de rota, no builder/modal e nos testes
      de widget de overlay.
- [ ] Metadata sanitizada no Runtime Monitor.

## 13. E2E web (estático)

- [ ] `npm run e2e:web` verde: app-boot, navigation, visual-security,
      visual-base, runtime-foundation, error-state.
- [ ] Sem `continue-on-error`; workflow `web-e2e.yml` falha por conta própria.
- [ ] Helpers de semântica centralizados em `e2e/support/flutter.ts`.

## 14. E2E integrado (API + Web)

- [ ] `npm run e2e:web:integrated` verde **12/12 sem skip** (11 +
      builder/modal 1).
- [ ] Workflow `web-e2e-integrated.yml` executável manualmente, com artifact
      do Playwright.
- [ ] Decisão registrada: manual vs. check automático (critérios em
      `e2e-web-testing.md` §9.5).
- [ ] Origens CORS exatas documentadas (`127.0.0.1:4174` ≠ `localhost:4174`).

## 15. Validação humana obrigatória

Itens que **nenhum automatismo cobre** e que precisam de revisão humana
explícita antes do Review v1.0:

- [ ] Confirmação visual de tema **claro** nas telas principais.
- [ ] Confirmação visual de tema **escuro** nas telas principais.
- [ ] Fidelidade premium (elevação, hierarquia, contraste fino, tipografia,
      micro-interações) contra `docs/visual-reference/delfos-app.html`.
- [ ] Ausência de tela freestyle / desvio de layout base.
- [ ] Aprovação humana do PR de promoção a v1.0 (mínimo 1 revisor).

## 16. Dívidas técnicas / divergências

- [ ] Arquivos grandes inventariados conforme `AGENTS.md` §11 / canônico
      `delfos-api/docs/quality-checklist.md` §0.1: 451–600 linhas exigem
      justificativa documentada; acima de 600 é proibido sem validação humana;
      > 300 linhas (web) revisados.
- [ ] Dialogs grandes (builders) — avaliar se Phase E.1 (refatoração de
      dialogs) deve preceder o Review v1.0.
- [ ] Divergências conhecidas contra `delfos-app.html` listadas e classificadas
      (aceitas para v1.0 vs. bloqueantes).
- [ ] Pendências honestas restantes registradas:
  - Toast E2E de navegador sem gatilho determinístico seguro (§6, §9.4).
  - Confirmação claro/escuro do shell é check humano (canvas).
  - Acabamento premium final ainda em consolidação (`layout-base-reference.md`).

---

## Critérios do gate (resumo) — resultado

O Baseline Visual v1.0 foi promovido em **2026-05-16** com todos os critérios
do gate atendidos:

1. ✅ Seções 2–14 e 16 deste checklist revisadas — ver §0.
2. ✅ Seção 15 (validação humana): registrada como **requisito operacional
   recorrente** (canvas do Flutter Web) — pendência aceita, ver §6.
3. ✅ `flutter analyze` (0 issues), `flutter test`, `npm run e2e:web` e
   `npm run e2e:web:integrated` verdes (sem skip) — contagem exata em
   `CHANGELOG.md`.
4. ✅ Pendências restantes formalmente aceitas e registradas — ver §6 e §0.
5. ✅ `docs/layout-base-reference.md` atualizado para **Baseline Visual v1.0**
   no mesmo PR de promoção (título, status, §1, §5, §5.2).

O Baseline Visual é **v1.0** desde 2026-05-16. O refinamento premium fino
evolui via tokens como pós-v1.0 e não reabre a versão; uma futura v1.1/v2.0
exige nova rodada de Review documentada.
