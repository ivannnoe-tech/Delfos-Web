# E2E de navegador - delfos-web

> Status: documento normativo
> Escopo: camada inicial de smoke E2E em navegador com Playwright.

Esta camada valida o que o usuario realmente ve no navegador, complementando
`flutter test` (unit/widget). Ela e **separada** de `flutter test` e roda em
ferramenta Node propria.

## 1. O que e

- Ferramenta: Playwright (`@playwright/test`), apenas Chromium.
- Alvo: build estatico do Flutter Web (`build/web`) servido localmente.
- Sem producao, sem API real, sem secrets reais.
- O Flutter Web pinta texto em `<canvas>`; o smoke habilita a arvore de
  semantica/acessibilidade do Flutter para inspecionar o conteudo via DOM.

## 2. Estrutura

```text
delfos-web/
  package.json            # devDependency Playwright + scripts e2e:web
  playwright.config.ts    # baseURL, workers=1, retries em CI, trace, html report
  e2e/
    support/
      static-server.mjs   # servidor estatico zero-dependencia de build/web
      flutter.ts          # rotas + helpers (boot, semantica, texto acessivel)
      sensitive.ts        # placeholders fake + padroes proibidos
    tests/
      app-boot.spec.ts
      navigation.spec.ts
      visual-security.spec.ts
      runtime-foundation.spec.ts
      error-state.spec.ts
```

## 3. Instalar os browsers do Playwright

```bash
cd delfos-web
npm install
npm run e2e:web:install-browsers   # baixa apenas o Chromium
```

## 4. Rodar o E2E local

1. Gerar o build do Flutter Web com placeholders de desenvolvimento:

```bash
flutter build web --release \
  --dart-define=API_URL=http://127.0.0.1:3999 \
  --dart-define=DELFOS_ADMIN_KEY=e2e-web-fake-admin-key-not-a-real-secret \
  --dart-define=DELFOS_TENANT_ID=e2e-web-fake-tenant \
  --dart-define=DELFOS_ACTOR_ID=e2e-web-fake-actor \
  --dart-define=DELFOS_ACTOR_ROLE=owner
```

2. Rodar o smoke (o Playwright sobe o servidor estatico sozinho):

```bash
npm run e2e:web            # headless
npm run e2e:web:headed     # com navegador visivel
```

O relatorio HTML fica em `playwright-report/` (nao versionado).

## 5. Placeholders de ambiente

Todos os `--dart-define` usados no E2E sao **fake** e nunca representam valor de
producao:

| Variavel | Valor de E2E | Observacao |
|---|---|---|
| `API_URL` | `http://127.0.0.1:3999` | Porta morta de proposito: nenhuma API e contatada. |
| `DELFOS_ADMIN_KEY` | `e2e-web-fake-admin-key-not-a-real-secret` | Chave fake; nunca usar valor real. |
| `DELFOS_TENANT_ID` | `e2e-web-fake-tenant` | Tenant ficticio. |
| `DELFOS_ACTOR_ID` | `e2e-web-fake-actor` | Ator ficticio. |
| `DELFOS_ACTOR_ROLE` | `owner` | Role temporaria da foundation. |

## 6. O que o smoke cobre

- **app-boot**: app monta, sem crash, layout base (sidebar) aparece.
- **navigation**: rotas principais (Fontes, Credenciais, De-Para, Datasets,
  Queries, Dashboards, Relatorios, Execucoes) carregam sem quebrar.
- **visual-security**: nenhuma rota renderiza admin key, bearer token, JWT,
  connection string, bloco de chave privada ou atribuicao de senha.
- **runtime-foundation**: a tela de Execucoes nao sugere execucao real de
  conector.
- **error-state**: com API inalcancavel, a tela mostra erro seguro, mantem o
  shell e nao vaza secret no texto de erro.

## 7. O que o smoke nao cobre

- Fluxos com dados reais de catalogo (precisa de `delfos-api` + seed).
- Formularios, modais, filtros e jornadas completas de CRUD.
- Tema claro/escuro e regressao visual pixel-perfect.
- Firefox e WebKit (apenas Chromium nesta fase).
- Execucao real de conector, dispatch real e descriptografia real - seguem
  bloqueados e fora de escopo.

## 8. CI

Existe o workflow opcional `.github/workflows/web-e2e.yml` (build Flutter Web +
Playwright Chromium). Ele **ainda nao e um status check obrigatorio** em branch
protection: o E2E de navegador para Flutter Web depende da arvore de semantica e
precisa de um periodo de estabilizacao antes de bloquear merges. Mesmo opcional,
o workflow falha por conta propria se o smoke falhar (sem `continue-on-error`).

Tornar obrigatorio apenas quando o job estiver estavel e reprodutivel.
