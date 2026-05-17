# Web Foundation Checkpoint

> **Registro histórico.** Este checkpoint descreve a foundation do `delfos-web`
> *antes* da Execution Phase. O estado atual (UX premium declarativa: builders
> interativos, semantic/explainability/template UX, premium states, theme
> toggle) está em [`web-execution-phase-checkpoint.md`](./web-execution-phase-checkpoint.md).
> Mantido como histórico do ponto de partida.
>
> Checkpoint curto do estado atual do `delfos-web` apos as melhorias de
> catalogos, vinculos declarativos, readiness foundation, builders
> declarativos, previews demo, responsividade e Design System Foundation.

## 1. Visao geral

O `delfos-web` e o frontend Flutter Web do Delfos Analytics. Hoje ele entrega
uma foundation administrativa/funcional para consumir catalogos declarativos do
`delfos-api`, visualizar detalhes e abrir previews demonstrativos.

O estado atual e intencionalmente foundation: util, navegavel e validado, mas
ainda nao e a UI premium final do produto. Referencias HTML/mockups devem ser
tratadas como direcao visual futura, nao como fonte para copia literal.

O ciclo declarativo revisado neste checkpoint segue a navegação demonstrável do
MVP:

```text
Fontes -> Credenciais -> De-Para -> Datasets -> Queries -> Dashboards -> Relatórios -> Execuções
```

O vínculo técnico entre entidades continua:

```text
connection
  -> credentialRef / hasCredentialReference
  -> dataset
      -> field-mappings por datasetKey
      -> query-definition por datasetId
          -> dashboard-definition/widgets por queryDefinitionId
              -> report-definition por queryDefinitionId/dashboardDefinitionId
              -> preview demo
```

Esse ciclo e apenas foundation/declarativo. Ele nao executa query real, nao
testa conexao real, nao faz discovery real, nao faz sync/ingestao e nao usa
conector real ou local agent.

## 1.1 Hardening MVP declarativo

O shell e as telas principais foram revisados para manter a mesma linguagem de
foundation administrativa:

- sidebar em ordem de demo: Fontes, Credenciais, De-Para, Datasets, Queries,
  Dashboards, Relatórios e Execuções;
- labels visuais principais em PT-BR, com acentos quando aplicável;
- ações de mutação ocultas para `viewer`;
- `owner`, `admin` e `operator` mantêm as ações permitidas por cada contrato
  atual;
- erros visíveis continuam passando por `AppError`/views sanitizadas com
  `requestId` e `correlationId` quando disponíveis;
- campos com nomes sensíveis continuam omitidos em tags, metadata, settings,
  options, visualization, filters, parameters, exportOptions, blocks, widgets e
  sections antes de renderizar e, quando aplicável, antes de enviar payload;
- previews continuam demonstrativos e reports não possuem preview/export real.

## 2. Configuracao atual

Configuracao por `--dart-define`:

- `API_URL`: base URL do `delfos-api`.
- `DELFOS_ADMIN_KEY`: chave administrativa temporaria da foundation.
- `DELFOS_TENANT_ID`: tenant usado pelos catalogos e previews.
- `DELFOS_ACTOR_ID`: ator tecnico temporario.
- `DELFOS_ACTOR_ROLE`: role temporaria, como `owner`, `admin`, `operator` ou `viewer`.

O fluxo local Windows com Flutter em `.local-tools` esta documentado em
[`docs/local-development.md`](./local-development.md).

O alvo suportado atualmente e Flutter Web JS build:

```bash
flutter build web
```

Wasm permanece futuro/experimental.

## 3. Telas implementadas

- Home tecnica.
- Status da API.
- `/catalog/connections`.
- `/catalog/credentials`.
- `/catalog/field-mappings`.
- `/catalog/datasets`.
- `/catalog/query-definitions`.
- `/catalog/dashboard-definitions`.
- `/catalog/report-definitions`.
- `/runtime/execution-requests`.
- Query Preview Demo dentro do detalhe de query-definition.
- Dashboard Preview Demo full-page.
- Query Definition Builder Foundation.
- Dashboard Builder Foundation.
- Widget Builder Foundation dentro de dashboard definitions.
- Report Builder Foundation.

## 4. Catalogos

### Datasets

Lista datasets declarativos do `delfos-api`, com busca, filtros, cards,
contadores e painel de detalhe conforme o fluxo atual. Em telas estreitas, a
experiencia prioriza lista em uma coluna e evita overflow horizontal.

O detalhe de Dataset tambem mostra o bloco `Mapeamentos / De-Para`, carregando
field mappings declarativos por `datasetKey` quando o contrato permite. O bloco
exibe contagem, status foundation, resumo seguro de origem/destino, tipo,
transform e `connectionId` quando disponivel, sempre usando a sanitizacao da
feature de field mappings para omitir nomes com aparencia sensivel.

Limitacao contratual atual: `field-mappings` se relaciona com datasets por
`datasetKey`, nao por `datasetId`. Por isso o vinculo visual usa
`GET /api/v1/field-mappings?tenantId=...&datasetKey=...` e nao tenta inferir
relacoes inexistentes. O CTA `Abrir De-Para` navega para
`/catalog/field-mappings?datasetKey=...`, aplicando filtro inicial na tela de
De-Para.

Este bloco nao executa query real, discovery, validacao real de schema, sync,
ingestao, conector real ou local agent. Ele apenas expõe o estado declarativo
do dataset dentro do fluxo foundation.

### Connections UI Foundation

Lista connections declarativas do `delfos-api` em `/catalog/connections`, com
busca local, filtros simples, cards e painel de detalhe seguro. A tela mostra
somente metadados de foundation, `hasCredentialReference`, headers permitidos e
metadata sanitizada. A criacao usa apenas campos declarativos seguros e
`credentialRef` opcional; a edicao fica restrita a metadados seguros.

A tela tambem permite associar ou remover uma credencial existente de forma
declarativa quando o contrato de `PATCH /api/v1/connections/:id` estiver
habilitado e a role temporaria permitir mutacao de connections (`owner`,
`admin` ou `operator` no checkpoint atual). O seletor carrega credentials pela
feature de credenciais e exibe somente nome, tipo, provider, status,
`maskedPreview` e `credentialRef`.

Limitacao contratual atual: responses de connections nao retornam
`credentialRef`, apenas `hasCredentialReference`. Por isso o detalhe da fonte
mostra dados completos da credencial somente quando a listagem de credentials
traz uma credencial com `connectionId` igual ao ID da connection; caso contrario,
mostra apenas que existe referencia cadastrada pela API.

Esta tela nao executa teste real de conexao, discovery, sync, ingestao, conector
real ou local agent. Ela tambem nao cria credencial secreta, nao pede token,
senha ou API key real e nao persiste segredo aberto no frontend.

### Credentials UI Foundation

Lista credentials protegidas do `delfos-api` em `/catalog/credentials`, com
busca local, filtros por status/tipo/provider, cards e painel de detalhe seguro.
A tela exibe apenas metadados permitidos pelo contrato: nome, tipo, provider,
status, `credentialRef`, `maskedPreview` quando disponivel e timestamps de
auditoria.

Criacao, rotacao e revogacao ficam disponiveis somente quando a role temporaria
configurada e `owner` ou `admin`, conforme o contrato atual da API. Campos de
segredo sao write-only: o valor e enviado apenas para `POST` ou `rotate`, nao e
renderizado depois do envio, nao e salvo localmente e nao aparece em mensagens
de erro da UI.

Esta tela nao executa teste real de conexao, discovery, sync, ingestao, conector
real ou local agent. Uma credencial cadastrada nao significa que uma fonte foi
testada ou validada contra sistemas de cliente.

### Field Mappings / De-Para UI Foundation

Lista field mappings declarativos do `delfos-api` em
`/catalog/field-mappings`, com busca local, filtros por dataset, connection e
status, cards, contadores e painel de detalhe seguro. A tela exibe somente
campos previstos no contrato atual: `id`, `tenantId`, `connectionId`,
`datasetKey`, `sourcePath`, `targetField`, `targetType`, `required`,
`transform`, `status`, `createdAt` e `updatedAt`.

Criacao, edicao e desativacao usam os contratos existentes
`POST /api/v1/field-mappings`, `PATCH /api/v1/field-mappings/:id?tenantId=...`
e `DELETE /api/v1/field-mappings/:id?tenantId=...` quando a role temporaria e
`owner`, `admin` ou `operator`. Nao existe endpoint de detalhe por ID neste
checkpoint; o painel de detalhe usa o item retornado pela listagem.

Valores com nomes sensiveis em paths/campos sao omitidos na UI. A tela nao
renderiza metadata sensivel e nao usa erro bruto em mensagens visiveis.

Esta tela nao executa discovery real de schema, validacao real de dados, query
real, sync, ingestao, conector real ou local agent. Um De-Para cadastrado e
apenas uma associacao declarativa entre campo de origem e campo logico Delfos.

### Query Definitions

Lista query definitions declarativas, com busca, filtros, cards, contadores,
detalhe e acesso ao Query Preview Demo.

O detalhe mostra o bloco `Dataset`, resolvendo o dataset relacionado por
`datasetId` quando o contrato permite. A partir do dataset resolvido, o web
carrega os field mappings por `datasetKey`, reaproveitando o mesmo provider do
detalhe de Dataset. A tela mostra:

- dataset relacionado;
- status/type/timestamps/IDs seguros do dataset;
- mapeamentos encontrados;
- mapeamentos incompletos quando inferivel por status diferente de `active`;
- avisos de `Query declarativa`, `Preview demonstrativo`, `Execucao real futura`
  e ausencia de validacao contra fonte real.

Se a query definition nao trouxer relacao clara com dataset, a UI mostra estado
neutro e nao infere relacao por nome, tag ou metadata.

O CTA `Abrir De-Para` navega para
`/catalog/field-mappings?datasetKey=...` quando o `datasetKey` esta disponivel.
O preview continua demonstrativo e nao executa query real.

A tela tambem oferece um Query Definition Builder Foundation para roles
`owner`, `admin` e `operator`. O formulario usa somente os campos reais do
contrato de query definitions: `datasetId`, `queryKey`, `name`, `description`,
`status`, `type`, `metrics`, `dimensions`, `filters`, `sorts`, `defaultLimit`,
`timeField`, `allowedGranularities`, `tags`, `metadata` e `settings`. O `POST`
inclui `tenantId`; o `PATCH` usa `tenantId` apenas na query string, conforme o
contrato. O formulario mostra readiness do dataset selecionado por
`datasetKey`, agrupa campos por identidade, contrato declarativo, campos/filtros
e JSON seguro, omite tags/chaves/valores sensiveis e deixa claro que a query
segue declarativa, sem SQL builder avancado, execucao real, discovery real,
sync ou ingestao.

### Dashboard Definitions

Lista dashboard definitions declarativas, com busca, filtros, cards,
contadores, painel de detalhe responsivo e acesso ao Dashboard Preview Demo.
A seta do card continua abrindo o preview demo em tela cheia.

O detalhe mostra o bloco `Queries / Prontidao`, usando apenas
`widgets[].queryDefinitionId` como relacao entre widget/dashboard e
query-definition. Para cada query resolvida, o web reaproveita a prontidao de
Query Definition para exibir dataset e field mappings. A tela mostra:

- widgets/secoes declarados;
- widgets com `queryDefinitionId`;
- queries resolvidas;
- queries com dataset resolvido;
- datasets com mapeamentos;
- mapeamentos incompletos quando inferivel;
- CTAs para preview demo, Query Definitions, Datasets e De-Para filtrado por
  `datasetKey` quando disponivel.

Se um widget nao trouxer `queryDefinitionId`, a UI mostra estado neutro e nao
infere relacao por nome, tipo ou metadata. O dashboard continua declarativo:
runtime real e execucao real ficam para fase futura.

A tela tambem oferece um Dashboard Builder Foundation para roles `owner`,
`admin` e `operator`. O formulario usa somente os campos reais do contrato:
`dashboardKey`, `name`, `description`, `status`, `visibility`, `layout`,
`sections`, `widgets`, `filters`, `tags`, `metadata` e `settings`. Sections e
widgets sao editados de forma simples, sem drag-and-drop avancado, e o layout
continua apenas declarativo.

O Widget Builder Foundation vive dentro do formulario de Dashboard Definition.
Ele permite presets seguros para KPI, Chart, Table, Ranking e Text/Info, sempre
serializando para campos reais de widget (`type`, `queryDefinitionId`,
`sectionKey`, `order`, `size`, `position`, `visualization` e `options`).
Ranking nao existe como `widgets.type` no contrato atual; por isso e persistido
como preset seguro sobre `type=chart`, `visualization.chartType=bar` e
`options.foundationPreset=ranking`. O preview local do widget e apenas visual e
declarativo: nao executa query real, nao representa dados reais e nao substitui
o Dashboard Preview Demo.

Os builders de query, dashboard e widget passaram por hardening de UX: dialogs
com largura responsiva, campos agrupados por contexto, mensagens de escopo
padronizadas, JSON livre sanitizado e tags sensiveis omitidas no payload final.
Roles `viewer` continuam sem acoes de mutacao, mas podem visualizar detalhes,
readiness e previews demo.

### Report Definitions

Lista report definitions declarativas em `/catalog/report-definitions`, com
busca, filtros, cards, contadores e painel de detalhe seguro. A tela consome os
endpoints reais de `report-definitions` da API foundation e usa somente o
contrato administrativo: `reportKey`, `name`, `description`, `status`,
`visibility`, `queryDefinitionId`, `dashboardDefinitionId`, `layout`,
`sections`, `blocks`, `filters`, `parameters`, `exportOptions`, `tags`,
`metadata` e `settings`.

O formulario de Report Builder Foundation agrupa identidade, origem
declarativa, estrutura do relatorio, parametros/filtros/exportacao declarativa
e JSON seguro. `queryDefinitionId` e `dashboardDefinitionId` sao referencias
opcionais; quando resolvidas pela listagem existente, a UI mostra resumo
declarativo da query, dataset e dashboard. Quando nao resolvidas, mostra estado
neutro e nao infere relacao por nome, tag ou metadata.

Criacao, edicao e arquivamento usam `POST`, `PATCH` e `DELETE` do contrato de
report definitions para roles `owner`, `admin` e `operator`. Roles `viewer`
continuam sem acoes de mutacao. O `DELETE` e tratado pela API como archive
declarativo.

A tela nunca gera PDF, Excel ou CSV real, nunca executa query real, nao abre
runtime real e nao agenda/envia relatorio. Tags, metadata, settings,
exportOptions, filters, parameters e blocks/options sao sanitizados para omitir
campos com nomes sensiveis antes de renderizar ou persistir.

### Runtime / Execution Requests

Lista solicitacoes declarativas de execucao futura em
`/runtime/execution-requests`, consumindo os endpoints reais da Runtime &
Connectors Contracts Foundation:

- `GET /api/v1/runtime/execution-requests?tenantId=...`;
- `GET /api/v1/runtime/execution-requests/:id?tenantId=...`;
- `POST /api/v1/runtime/execution-requests`.
- `GET /api/v1/runtime/execution-requests/:id/events?tenantId=...`;
- `POST /api/v1/runtime/execution-requests/:id/events`.
- `POST /api/v1/runtime/execution-requests/:id/dry-run?tenantId=...`.
- `POST /api/v1/runtime/execution-requests/:id/demo-execute?tenantId=...`.

A tela mostra `requestKey`, `kind`, `status`, `mode`, `reason`, mensagem
segura, ator/role, timestamps, referencias (`queryDefinitionId`,
`dashboardDefinitionId`, `reportDefinitionId`, `connectionId`, `datasetId`) e
metadata sanitizada. Filtros locais por `kind`, `status` e `mode` e busca por
`requestKey`/referencia ficam disponiveis no monitor.

A criacao fica visivel somente para `owner`, `admin` e `operator`. `viewer`
continua sem acao de criacao. O formulario cria apenas uma solicitacao
foundation para `query`, `dashboard` ou `report`, exigindo a referencia
obrigatoria conforme o `kind`, enviando `tenantId`, `kind`, `mode`, a
referencia selecionada e `metadata` sanitizada.

O detalhe da solicitacao tambem mostra a `Timeline foundation` de eventos
tenant-scoped. A timeline exibe `eventType`, transicao de status quando
disponivel, mensagem, reason, ator/role, timestamp e metadata sanitizada. O
filtro por `eventType` usa o contrato remoto quando selecionado.

Roles `owner`, `admin` e `operator` podem registrar evento administrativo
seguro pela UI usando o contrato de eventos: `note_added` sem alteracao de
status, `status_changed` com `nextStatus`, ou os eventos de status
`accepted`, `blocked`, `failed`, `completed_demo` e `not_supported`. `viewer`
nao ve a acao de registrar evento. Apos criar evento, a timeline e o detalhe da
execution request sao recarregados.

Roles `owner`, `admin` e `operator` tambem podem acionar o dry-run
administrativo de prontidao declarativa no detalhe da execution request.
O resultado mostra `ready`, `recommendedStatus`, `mode=dry_run`, checks,
warnings, blockers, message e reason sanitizados. Apos o dry-run, lista,
detalhe e timeline sao recarregados para refletir o evento seguro criado pela
API e a possivel atualizacao administrativa de status. `viewer` nao ve a acao.

Roles `owner`, `admin` e `operator` tambem podem acionar a execucao demo
controlada. A UI chama `demo-execute` sem body, mostra loading local e exibe
apenas o resultado ficticio seguro por `kind`: status, `mode=demo`,
`generatedAt`, `ready`, summary, contadores, `demoResult`, message e reason
sanitizados. O bloco deixa explicito que nao executa query real, nao chama
conector, nao acessa fonte de cliente e nao gera PDF/Excel/CSV real. Apos a
acao, lista, detalhe e timeline sao recarregados para mostrar o evento
foundation criado pela API. `viewer` nao ve a acao.

Esta tela nao executa runtime real, nao chama conector real, nao executa query
real, nao cria fila/worker/cache/scheduler, nao faz sync/ingestao, nao chama
local agent, nao testa conexao real, nao descriptografa credenciais, nao gera
PDF/Excel/CSV e nao envia e-mail. Ela apenas registra e monitora contratos
administrativos para uma fase futura.

## 5. Preview Demo

Todo preview atual e demo.

- Nao executa dado real.
- Nao acessa banco, API ou arquivo de cliente.
- Nao representa execucao real.
- Nao substitui runtime final de dashboard.

Query Preview Demo usa o endpoint de preview demo de query definition e exibe:

- badge `mode=demo`;
- aviso de dados demonstrativos;
- tabela limpa com columns/rows;
- detalhes tecnicos colapsados;
- estados `loading`, `empty`, `error` e `configurationIncomplete`.

Dashboard Preview Demo usa endpoint de preview demo de dashboard definition e
exibe:

- header demo;
- aviso de dados demonstrativos;
- widgets em grid;
- cards de KPI/chart/table/ranking;
- agrupamento por `sections` do dashboard definition;
- detalhes tecnicos colapsados.

O usuario deve sempre ver `mode=demo` e/ou aviso demonstrativo quando estiver
em um preview.

## 6. Design System Foundation

O Design System Foundation vive em:

- `lib/core/theme/`;
- `lib/shared/widgets/`;
- `lib/shared/widgets/catalog/`;
- [`docs/design-system.md`](./design-system.md).

O estado atual consolida tokens e componentes base para:

- cores semanticas;
- light/dark mode;
- espacamentos;
- radius;
- sombras discretas;
- tipografia foundation;
- cards;
- badges;
- toolbars;
- filtros;
- estados empty/error/loading/configuration.

Esta base nao e a identidade visual premium final. Futuras evolucoes devem
evoluir tokens e componentes compartilhados em vez de criar estilos locais nas
features.

## 7. Responsividade

- Desktop: catalogos aproveitam melhor a largura; dashboard definitions pode
  renderizar cards em grid; dashboard preview usa grid de widgets.
- Tablet: toolbar, filtros e cards quebram linha quando necessario.
- Mobile: uma coluna, scroll vertical natural e foco em evitar overflow
  horizontal.

Limitacoes conhecidas:

- responsividade mobile avancada ainda pode evoluir;
- alguns fluxos ainda sao foundation/admin e nao experiencia final polida;
- previews continuam demonstrativos.

## 8. Limitacoes conhecidas

- UI premium final ainda futura.
- Login/JWT/OAuth nao implementados.
- Conectores reais nao implementados.
- Execucao real nao implementada.
- Runtime Monitor atual registra apenas execution requests foundation.
- Builders atuais sao foundation/declarativos, nao builders premium.
- Dashboard runtime final nao implementado.
- Report runtime/export real nao implementado.
- Local agent nao implementado.
- Wasm experimental/futuro.
- i18n completo futuro.

## 9. Fora de escopo salvo tarefa explicita

- Nao transformar builders foundation em runtime real ou builder premium sem tarefa explicita.
- Nao criar query builder real ou editor SQL avancado.
- Nao criar conector.
- Nao criar execucao real.
- Nao criar JWT/login/OAuth.
- Nao copiar HTML/CSS externo.
- Nao fazer redesign premium sem aprovacao.
- Nao adicionar dependencias sem revisao.

## 10. Proximos caminhos possiveis

Opcoes futuras, sem decisao de implementacao neste checkpoint:

- Credentials UI foundation v2 com vinculos operacionais quando auth final e
  permissoes completas existirem.
- Dashboard Builder premium ou runtime real.
- Report runtime/export real.
- Login/Auth real.
- UI premium baseada nos mockups.
- Responsividade mobile avancada.
- CI configurado com `flutter analyze`, `flutter test`, `commitlint` (job dedicado em PRs)
  e markdown lint (ver `.github/workflows/ci.yml`). `flutter build web` no CI permanece
  como evolucao futura. E2E Playwright (`.github/workflows/web-e2e.yml`) e opcional.

## 11. Validacao atual esperada

Comandos esperados antes de concluir alteracoes relevantes:

```bash
flutter analyze
flutter test
flutter build web
```

O `flutter build web` pode emitir aviso conhecido de Wasm por
`flutter_secure_storage_web`. Isso nao bloqueia o alvo atual, que e Flutter Web
JS build.
