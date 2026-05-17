# Índice da documentação — `delfos-web`

Índice arquivo a arquivo da documentação do `delfos-web` (Flutter Web),
agrupado por tema. Este `docs/README.md` substitui o antigo `operations.md`
(que indexava apenas 4 documentos) e passa a ser o índice único de `docs/`.

Leitura obrigatória antes de codar está listada no `README.md` da raiz e no
`AGENTS.md` — este índice é um mapa de navegação, não a lista de governança.

## Arquitetura

| Documento | Conteúdo |
|---|---|
| [`frontend-architecture.md`](./frontend-architecture.md) | Arquitetura do frontend: camadas `data/domain/application/presentation`, Riverpod, go_router, breakpoints, regra de arquivos grandes. |
| [`web-foundation-checkpoint.md`](./web-foundation-checkpoint.md) | Checkpoint curto do estado atual da foundation web (catálogos, previews demo, responsividade, Design System Foundation). |

## Design System

| Documento | Conteúdo |
|---|---|
| [`design-system.md`](./design-system.md) | Documento normativo do Design System: tokens, componentes base, layouts, estados, botões, cards, tabelas, formulários, white label. |
| [`widget-catalog.md`](./widget-catalog.md) | Catálogo de widgets compartilhados com status (Implementado / Planejado / Não iniciado / Depreciado); descrição completa dos 6 estados e do `DelfosToast`. |
| [`chart-renderer.md`](./chart-renderer.md) | Contrato `ChartRenderer` e adapters (`fl_chart`, `graphic`); features nunca importam libs de gráfico direto. |
| [`accessibility.md`](./accessibility.md) | Padrão mínimo de acessibilidade para telas, formulários, gráficos e dashboards. |
| [`responsive-checklist.md`](./responsive-checklist.md) | Checklist para criar ou revisar telas responsivas. |
| [`frontend-error-handling.md`](./frontend-error-handling.md) | Tratamento de erros de API, validação, rede e estados vazios. |

## Testes

| Documento | Conteúdo |
|---|---|
| [`e2e-web-testing.md`](./e2e-web-testing.md) | E2E de navegador com Playwright: suíte estática `e2e:web` e suíte integrada `e2e:web:integrated`, separadas de `flutter test`. |

## Operação

| Documento | Conteúdo |
|---|---|
| [`build-and-release.md`](./build-and-release.md) | Fluxo base de build, validação e release do frontend. |
| [`local-development.md`](./local-development.md) | Fluxo curto para executar o `delfos-web` apontando para o `delfos-api` local (validado no Windows com Flutter em `.local-tools`). |

## ADR

| Documento | Conteúdo |
|---|---|
| [`adr/README.md`](./adr/README.md) | Índice das Architecture Decision Records do `delfos-web` (esquema `WEB-ADR-NNNN`) e nota sobre ADRs cross-repo. |

As ADRs individuais (`adr/web-adr-0001`..`web-adr-0006` e o template
`web-adr-0000`) estão listadas no índice acima.

## Referência visual

| Documento | Conteúdo |
|---|---|
| [`layout-base-reference.md`](./layout-base-reference.md) | Baseline Visual v1.0 — layout base oficial (shell, grid, Design System); referência + ponteiros. |
| [`baseline-visual-v1-checklist.md`](./baseline-visual-v1-checklist.md) | Checklist objetivo e auditável do gate da Baseline Visual v1.0 Review. |
| [`visual-reference/README.md`](./visual-reference/README.md) | Mockups canônicos (`delfos-app.html`, `delfos-login.html`) que definem a aparência premium alvo. |

---

> A contagem de testes (Flutter / `e2e:web` / `e2e:web:integrated`) tem fonte
> única no [`CHANGELOG.md`](../CHANGELOG.md) (seção `[Unreleased]`).
