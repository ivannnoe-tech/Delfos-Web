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
      visual-base.spec.ts
      runtime-foundation.spec.ts
      error-state.spec.ts
    integrated/
      integrated-smoke.spec.ts
      builder-modal-smoke.spec.ts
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
  connection string (`mongodb://`, `sqlserver://`), bloco de chave privada,
  atribuicao de senha/segredo/token nem marcador `decrypted`. Os padroes
  proibidos vivem centralizados em `e2e/support/sensitive.ts`
  (`FORBIDDEN_PATTERNS`) e foram reforcados na Fase G.1.
- **visual-base** (Fase G): boot limpo do shell, presenca da chrome da topbar
  (pill de ambiente + busca visual) e sobrevivencia do shell numa rota de
  catalogo sem vazar segredo. Assercoes em texto semantico estavel — nao
  pixel-perfect.
- **runtime-foundation**: a tela de Execucoes nao sugere execucao real de
  conector.
- **error-state**: com API inalcancavel, a tela mostra erro seguro, mantem o
  shell e nao vaza secret no texto de erro.

## 7. O que o smoke nao cobre

- Fluxos com dados reais de catalogo (precisa de `delfos-api` + seed).
- Formularios, modais, filtros e jornadas completas de CRUD.
- Tema claro/escuro e regressao visual pixel-perfect. O tema padrao e fixado
  em `ThemeMode.light` (`lib/app.dart`) e coberto por `flutter test`; o
  Flutter Web pinta o fundo do scaffold no `<canvas>`, entao o tema nao e
  observavel pelo DOM sem amostragem fragil de pixel — a confirmacao visual
  de claro/escuro permanece um check humano.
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

## 9. Smoke E2E integrado API + Web (local/opcional)

O smoke das secoes anteriores roda contra um build estatico apontado para uma
porta morta. O **smoke integrado** valida o caminho real cliente -> API: um
build do Flutter Web ligado a um `delfos-api` rodando localmente com seed demo.

E uma tarefa **opcional**. Hoje pode ser executada de duas formas:

1. **Local**, pelo runbook em §9.1 — a API e iniciada manualmente, o Playwright
   apenas serve o build estatico e navega; nao sobe a API.
2. **Workflow manual de CI** (`.github/workflows/web-e2e-integrated.yml`,
   gatilho `workflow_dispatch`) — ver §9.5. Esse workflow sobe a stack inteira
   no runner (MongoDB de servico + API + seed + build Web + Playwright).

O integrado **nao e um status check automatico de PR**: ele cruza dois
repositorios independentes (`delfos-web` + `delfos-api`) e uma falha do `main`
do `delfos-api` poderia reprovar um PR de `delfos-web` sem relacao. Por isso ele
segue **somente manual**. Ver §9.5 para a analise de promocao a check
automatico e os criterios para tanto.

**Resultado esperado:** o smoke integrado passa **12/12 sem skip** (11 casos em
`integrated-smoke.spec.ts` + 1 em `builder-modal-smoke.spec.ts`). O `test.skip`
condicional do builder/modal foi removido na Fase G.2 (CORS resolvido). Qualquer
skip novo neste suite e regressao — investigar, nao mascarar.

> **Banco da API e o E2E integrado.** O MongoDB citado aqui e os comandos
> `docker compose up -d mongo` sao **detalhe interno do `delfos-api`**, nao uma
> dependencia do `delfos-web`. O `delfos-api` aprovou (ADR-0035) migrar o banco
> primario de MongoDB para PostgreSQL de forma faseada; quando isso ocorrer, o
> runbook abaixo passara a subir PostgreSQL no lugar de MongoDB. Essa troca **e
> transparente para o `delfos-web`**: o contrato REST nao muda e nenhum
> client/provider/repository do web e afetado.

### 9.1 Runbook

1. Subir o `delfos-api` local com banco de teste e seed demo:

```bash
cd delfos-api
npm ci
docker compose up -d mongo          # ou aponte DELFOS_DATABASE_URL para um Mongo de teste
cp .env.example .env                 # use uma DELFOS_ADMIN_KEY fake/dev, nunca real
npm run seed:dev                     # popula dados ficticios da foundation
npm run start:dev                    # API em http://localhost:3000
```

> **CORS.** O `.env.example` do `delfos-api` ja inclui `http://127.0.0.1:4174` e
> `http://localhost:4174` em `CORS_ORIGIN` — as origens do servidor estatico do
> E2E integrado. Se o `.env` local foi criado antes da Fase G.2, adicione essas
> duas origens a `CORS_ORIGIN` e **reinicie a API** para o build integrado
> conseguir consumir o catalogo. A whitelist e exata: `localhost` nao equivale a
> `127.0.0.1`. Sem coringa em nenhum ambiente.

2. Buildar o Flutter Web apontando para a API local (valores fake/dev; os
   `DELFOS_TENANT_ID`/`DELFOS_ACTOR_ID` devem corresponder ao seed local):

```bash
cd delfos-web
flutter build web --release \
  --dart-define=API_URL=http://localhost:3000 \
  --dart-define=DELFOS_ADMIN_KEY=<mesma admin key fake do .env da API> \
  --dart-define=DELFOS_TENANT_ID=<tenantId demo do seed local> \
  --dart-define=DELFOS_ACTOR_ID=<actorId demo do seed local> \
  --dart-define=DELFOS_ACTOR_ROLE=owner
```

3. Rodar o smoke integrado (o Playwright sobe so o servidor estatico):

```bash
npm run e2e:web:integrated
```

### 9.2 O que o smoke integrado cobre

- App monta e renderiza o layout base contra a API viva.
- Rotas principais (Fontes, Credenciais, De-Para, Datasets, Queries,
  Dashboards, Relatorios, Execucoes) carregam um estado coerente — dados demo,
  lista vazia ou erro seguro, todos validos.
- Uma tela de catalogo (Datasets) renderiza um corpo coerente abaixo do
  cabecalho — entity-row de dados demo OU um estado canonico — nunca um corpo
  em branco. Linhas especificas do seed nao sao assertadas.
- Nenhuma rota vaza admin key, token, JWT ou connection string.
- A tela de Execucoes nao sugere execucao real de conector.
- O builder/modal de Query (ver §9.3) abre, expoe o shell e fecha — sem skip
  condicional desde a Fase G.2.

Nao asserta linhas especificas do seed (seria fragil) nem habilita execucao
real, dispatch ou descriptografia — tudo isso segue bloqueado e fora de escopo.

### 9.3 Builder/modal smoke (Fase G.1)

`e2e/integrated/builder-modal-smoke.spec.ts` cobre, de forma leve e nao
fragil, a jornada de abrir um builder declarativo:

- abre a tela de catalogo Queries;
- aciona "Nova query" via texto semantico estavel (`clickSemanticByText`);
- confirma que o shell do modal aparece com titulo (`Nova query declarativa`)
  e acoes primarias (`Criar query`, `Cancelar`);
- roda o scan anti-segredo no texto do modal;
- fecha pelo `Cancelar` — abrir/fechar apenas, **sem criar dado, sem salvar e
  sem alterar payload**;
- confirma que a tela de catalogo continua funcional depois.

O caso depende de a tela de catalogo ter carregado dados da API viva — a acao
"Nova query" so existe nesse estado.

> **CORS resolvido (Fase G.2).** Antes, o build integrado era servido por
> `static-server.mjs` em `http://127.0.0.1:4174`, enquanto a API local
> respondia sem `Access-Control-Allow-Origin` para essa origem (a `CORS_ORIGIN`
> nao a incluia e `localhost` nao equivale a `127.0.0.1`). O navegador
> bloqueava o fetch do catalogo, a tela caia no estado de erro seguro, a acao
> "Nova query" nao renderizava e o builder/modal smoke ficava `skipped`.
>
> A causa raiz era **somente configuracao de CORS** no `delfos-api`. A Fase G.2
> adicionou `http://127.0.0.1:4174` e `http://localhost:4174` a whitelist de
> `CORS_ORIGIN` (`.env.example` e workflow integrado de CI). Com isso o catalogo
> carrega de forma deterministica e o `test.skip` condicional foi **removido** —
> a presenca da acao "Nova query" passou a ser assercao obrigatoria. A whitelist
> permanece exata, sem coringa, em todos os ambientes (inclusive producao).
>
> A cobertura deterministica equivalente de builder -> modal -> fechar e de
> feedback de erro continua tambem em `flutter test`
> (`test/features/data_catalog/query_definition_builder_test.dart`).

### 9.4 Toast/feedback E2E — pendencia registrada

Nao ha um gatilho deterministico e nao fragil de toast de erro nos smokes de
navegador: falhas de carga de catalogo caem em estado inline
(`CatalogErrorView`), nao em toast; e o unico caminho de toast
(`DelfosToast.showError`) parte de uma falha de mutacao, que nao pode ser
forcada sem salvar/alterar payload — proibido nesta fase. Por isso o
toast/feedback E2E de navegador fica **registrado como pendencia**.

> **Reavaliado na Fase G.2.** O `_submit` do `query_definition_form_dialog.dart`
> apenas roda `Form.validate()` em submit invalido: o feedback e **inline**
> (`FormField` validators), nao um toast — abrir o builder e submeter vazio nao
> dispara `DelfosToast`. O unico caminho de toast continua sendo uma falha de
> mutacao real, que exigiria salvar payload. Como nao ha gatilho seguro e nao
> fragil, **nenhum** toast/feedback E2E de navegador foi adicionado em G.2; a
> pendencia permanece honesta e a cobertura fica em `flutter test`.
>
> **Reavaliado na Fase G.3 — pendencia formalmente aceita.** Os tres caminhos
> de toast foram revisados de novo contra as regras de escopo:
>
> - **Falha de carga de catalogo/datasets** (`_loadDatasets` -> `_showSafeMessage`):
>   so dispararia toast com a API inalcancavel; forcar isso exigiria derrubar a
>   API ou quebrar CORS — teste fragil e nao deterministico.
> - **Falha de mutacao** (`_runMutation` em create/update): o unico gatilho
>   deterministico seria submeter um payload que o servidor rejeita (ex.: chave
>   duplicada -> 409). Mesmo sem persistir dado, depende de preencher um
>   formulario multi-campo do builder pela arvore de semantica do canvas
>   (reconhecidamente fragil) e de conhecer uma chave do seed, acoplando o teste
>   ao seed. Nao e gatilho seguro nem estavel.
> - **Archive/delete** (`_confirmArchive` -> `_runMutation`): o caminho de
>   sucesso **altera estado persistente** (arquiva uma entidade do seed) — fora
>   de escopo nesta fase.
>
> Conclusao G.3: segue **sem gatilho seguro, deterministico e nao fragil** de
> `DelfosToast` em navegador. A pendencia fica **formalmente aceita**; a
> cobertura deterministica de feedback permanece em `flutter test` (abaixo).
> Nenhuma gambiarra (endpoint fake, fluxo artificial de producao, validator
> inline transformado em toast) foi introduzida.

A cobertura de feedback existe hoje, deterministica, em `flutter test`:
`delfos_toast_test.dart` (tons, live region, botao de fechar acessivel,
anti-segredo) e `query_definition_builder_test.dart` (jornada builder ->
submit -> toast de erro sanitizado -> fechar, com scan de padroes proibidos).

### 9.5 Workflow manual de CI integrado

O workflow `.github/workflows/web-e2e-integrated.yml` ("Web E2E Integrated
(optional)") executa o smoke integrado dentro do GitHub Actions. Ele e
**`workflow_dispatch` — manual**.

**Como disparar:**

1. Abrir a aba **Actions** do repositorio `delfos-web`.
2. Selecionar o workflow **"Web E2E Integrated (optional)"**.
3. Clicar em **"Run workflow"**, escolher o branch e confirmar.
4. Acompanhar o job `Integrated API + Web smoke`. O resultado esperado e
   **12/12 sem skip**.
5. Ao final, baixar o artifact **`playwright-report-integrated`** (relatorio
   HTML do Playwright, retencao de 7 dias) para inspecionar falhas.

**O que o workflow faz, de forma determinística:**

- Sobe um MongoDB **isolado** como service container (`mongo:8`), banco
  dedicado `delfos_e2e_integrated` — sem banco de producao.
- Faz checkout do `delfos-api` num path separado (`.delfos-api`), builda,
  roda `seed:dev` e sobe a API, com healthcheck em `http://127.0.0.1:3000/health`
  antes de prosseguir.
- Builda o Flutter Web apontado para a API local e roda o smoke integrado.
- Publica o relatorio do Playwright como artifact.

**Valores e seguranca:**

- Todos os valores sao **fake/nao-producao**: `DELFOS_E2E_ADMIN_KEY`
  (>= 32 chars, exigencia da config da API) e `DELFOS_E2E_TENANT_ID` sao
  placeholders. `ENCRYPTION_KEY_BASE64` e uma chave de exemplo insegura, so
  para o ambiente efemero do runner.
- **Nenhum secret real** e usado; nada vem de `secrets.*` do GitHub.
- **Nenhum connector real** e executado, nenhum dispatch real, nenhuma
  descriptografia real — o escopo de foundation continua bloqueado.
- O `CORS_ORIGIN` da API no workflow e a whitelist exata
  `http://127.0.0.1:4174,http://localhost:4174` (origens do servidor estatico
  do E2E). Sem coringa.

**Por que continua manual (analise de promocao a check automatico):** ver o
cabecalho do proprio arquivo de workflow e a §9 acima. Resumo: o job cruza dois
repositorios independentes; como check de PR, um `delfos-web` saudavel poderia
ser reprovado por uma quebra no `main` do `delfos-api`. Antes de promover a
`pull_request`/`push` (e mais tarde a required check), os criterios sao:

- N execucoes manuais consecutivas **verdes e estaveis** (sugestao: >= 5),
  sem flakiness de semantica do canvas;
- estrategia definida para o acoplamento cross-repo (ex.: fixar um `ref` do
  `delfos-api` ou rodar so contra tags estaveis);
- tempo de execucao do job medido e aceitavel para feedback de PR.

Enquanto esses criterios nao forem atendidos, o workflow permanece manual e
**nao** deve ser mascarado com `continue-on-error` nem virar required check.

## 10. Dependencia de versao do Flutter (risco conhecido)

O smoke (estatico e integrado) inspeciona a arvore de semantica/acessibilidade
do Flutter (`flt-semantics*`). Os nomes e a estrutura desses nos sao internos
do engine do Flutter Web e **podem mudar entre versoes do Flutter**.

Por isso:

- Os helpers de semantica ficam centralizados em `e2e/support/flutter.ts` —
  um unico ponto de ajuste se o engine mudar.
- Ao atualizar a versao do Flutter, **rodar o smoke E2E** (`npm run e2e:web`)
  antes de considerar o upgrade concluido.
- Esse acoplamento e a razao de o E2E de navegador permanecer opcional no CI
  ate estabilizar — ver secao 8 e `delfos-api/docs/branch-protection-checklist.md`.
