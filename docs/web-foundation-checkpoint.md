# Web Foundation Checkpoint

> Checkpoint curto do estado atual do `delfos-web` apos as melhorias de
> catalogos, previews demo, responsividade e Design System Foundation.

## 1. Visao geral

O `delfos-web` e o frontend Flutter Web do Delfos Analytics. Hoje ele entrega
uma foundation administrativa/funcional para consumir catalogos declarativos do
`delfos-api`, visualizar detalhes e abrir previews demonstrativos.

O estado atual e intencionalmente foundation: util, navegavel e validado, mas
ainda nao e a UI premium final do produto. Referencias HTML/mockups devem ser
tratadas como direcao visual futura, nao como fonte para copia literal.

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
- `/catalog/datasets`.
- `/catalog/connections`.
- `/catalog/credentials`.
- `/catalog/field-mappings`.
- `/catalog/query-definitions`.
- `/catalog/dashboard-definitions`.
- Query Preview Demo dentro do detalhe de query-definition.
- Dashboard Preview Demo full-page.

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
detalhe e acesso ao Query Preview Demo. Datasets e query definitions ainda
podem usar detalhe lateral/inline conforme o layout atual.

### Dashboard Definitions

Lista dashboard definitions declarativas. A tela nao usa painel lateral de
detalhe; a lista aproveita melhor a largura em desktop com grid responsivo.
A seta do card abre o Dashboard Preview Demo em tela cheia.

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
- Dashboard builder nao implementado.
- Query builder nao implementado.
- Criacao de dashboard pela UI nao implementada.
- Conectores reais nao implementados.
- Execucao real nao implementada.
- Local agent nao implementado.
- Wasm experimental/futuro.
- i18n completo futuro.

## 9. Fora de escopo salvo tarefa explicita

- Nao criar dashboard builder.
- Nao criar query builder.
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
- Datasets v2.
- Query Definitions v2.
- Dashboard Builder minimo.
- Widget Builder.
- Login/Auth real.
- UI premium baseada nos mockups.
- Responsividade mobile avancada.
- CI/commitlint futuro.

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
