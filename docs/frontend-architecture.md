# Arquitetura Frontend - Delfos Analytics Web

> Status: documento normativo.
> Stack: Flutter Web + Riverpod + go_router.
> Baseline visual: `docs/layout-base-reference.md` (Baseline Visual v1.0 —
> baseline oficial obrigatorio para toda tela nova ou alterada).

## Estado atual implementado

O `delfos-web` atualmente consome a foundation administrativa/declarativa do `delfos-api`.

Implementado (features presentes em `lib/features/`):

- home tecnico;
- status da API via `/health` (`api_status`);
- catalogo de datasets, query-definitions e dashboard-definitions (`data_catalog`);
- catalogo de report-definitions (`report_definitions`);
- telas de catalogo de conexoes (`connections`), credenciais (`credentials`) e mapeamentos De-Para / field mappings (`field_mappings`);
- requisicoes de execucao de runtime (`runtime`): Runtime Monitor Foundation com dry-run e demo-execute;
- builders declarativos para query, dashboard e report (composicao declarativa, sem execucao real);
- paineis de detalhe declarativos;
- consumo de `execution-preview` demo;
- headers temporarios via `--dart-define`;
- tratamento padronizado de erro com `requestId`/`correlationId` quando disponiveis;
- build suportado atualmente: Flutter Web JS (`flutter build web`).

Nao implementado no estado atual:

- login/JWT/OAuth real;
- refresh token;
- i18n completo com pipeline ARB/l10n e suporte EN completo;
- build Wasm suportado oficialmente;
- dashboard runtime final (renderizacao real de widgets com dados reais);
- query builder guiado;
- conector real;
- execucao real (execucao de conector real permanece PROIBIDA);
- exportacoes;
- white-label / configuracoes de empresa;
- preferencias de usuario;
- chamada direta para banco/API/arquivo de cliente.

---

## 1. Estrutura atual

```text
lib/
|-- main.dart
|-- bootstrap.dart
|-- app.dart
|-- core/
|   |-- config/
|   |-- router/
|   |-- theme/
|   |-- network/
|   |-- error/
|   `-- storage/
|-- shared/
|   |-- widgets/
|   |-- charts/
|   `-- layout/
`-- features/
    |-- home/
    |-- api_status/
    |-- data_catalog/        # datasets, query-definitions, dashboard-definitions
    |-- report_definitions/
    |-- runtime/             # requisicoes de execucao / Runtime Monitor Foundation
    |-- connections/
    |-- credentials/
    `-- field_mappings/      # mapeamentos De-Para
```

Features como `auth`/login real, dashboard runtime, `white_label` e `preferences` sao planejadas/futuras. Nao criar essas features sem escopo aprovado e alinhamento com o estado do backend.

---

## 2. Camadas por feature

Toda feature segue:

```text
features/<feature>/
|-- data/
|-- domain/
|-- application/
`-- presentation/
```

### data

- API clients
- DTOs
- mappers
- repositories

### domain

- entidades
- value objects
- regras puras simples

### application

- Riverpod providers
- controllers/state notifiers quando necessarios
- orchestration

### presentation

- pages
- widgets especificos
- composicao visual

---

## 3. Network

Toda chamada HTTP usa `dio` configurado em `lib/core/network/`.

Obrigatorio no estado atual:

- base URL via `API_URL`;
- headers foundation via `DELFOS_ADMIN_KEY`, `DELFOS_TENANT_ID`, `DELFOS_ACTOR_ID` e `DELFOS_ACTOR_ROLE`;
- tratamento padronizado de erro;
- request id/correlation id quando disponivel;
- timeout.

Planejado/futuro:

- interceptor de auth real;
- JWT;
- refresh token;
- tela de login/logout.

Features nao criam cliente HTTP proprio.

---

## 4. Roteamento

Usar `go_router`.

- rotas em `lib/core/router/routes.dart`
- router em `lib/core/router/app_router.dart`
- guards em `lib/core/router/guards.dart`
- nada de `Navigator.push` direto em features

Guards de auth real sao futuros e dependem do backend implementar auth real.

---

## 5. Estado

Usar Riverpod.

Regras:

- estado de tela fica em provider/controller;
- widget nao faz chamada HTTP direta;
- loading/error/empty sao modelados explicitamente;
- provider deve ser pequeno e testavel.

---

## 6. Tema

Tokens em `lib/core/theme/tokens.dart`.

- cores semanticas
- espacamento
- raio
- sombra
- tipografia
- breakpoints

Nenhuma feature usa cor hardcoded.

---

## 7. Design System

Componentes compartilhados em `lib/shared/widgets/`.

Ver `docs/design-system.md` e `docs/widget-catalog.md`.

Features devem usar componentes compartilhados para botoes, cards, estados, badges e superficies comuns.

A referencia visual oficial das telas (shell, grid, composicao do layout) e
`docs/layout-base-reference.md` — **Baseline Visual v1.0** (promovido em
2026-05-16): e o padrao oficial que toda tela nova/alterada deve seguir. O
refinamento premium fino evolui como pos-v1.0 via tokens.

---

## 8. Graficos

Usar `lib/shared/charts/chart_renderer.dart`.

Adapters concretos ficam em:

```text
lib/shared/charts/adapters/
```

Features nunca importam libs de grafico diretamente.

Dashboard runtime final ainda nao existe.

---

## 9. Breakpoints sugeridos

| Nome | Largura |
|---|---|
| mobile | < 640 |
| tablet | 640-1023 |
| desktop | 1024-1439 |
| wide | >= 1440 |

---

## 10. Testes

Estado atual:

- providers/repositories com unit test quando houver regra relevante;
- widgets compartilhados com widget test;
- telas de catalogo com loading/empty/error/configuracao;
- preview demo com sucesso, erro e vazio.

Futuro:

- integracao para login/dashboard/relatorio quando esses fluxos existirem.

Nao ha diretorio `integration_test/` no estado atual.

## 11. Codegen e build targets

`freezed`, `json_serializable`, `riverpod_generator` e `build_runner` permanecem disponiveis como preparacao futura. O codigo atual nao depende de geracao obrigatoria porque nao usa `part`, `*.g.dart`, `*.freezed.dart`, `@freezed` ou `JsonSerializable`.

O alvo operacional atual e Flutter Web JS. Wasm fica planejado/futuro e experimental neste projeto enquanto houver incompatibilidade com `flutter_secure_storage_web`.

---

## 12. Arquivos grandes

Fonte canonica da regra: `delfos-api/docs/quality-checklist.md` §0.1 (ver
tambem `AGENTS.md` §11 deste repositorio). **600 linhas e o limite maximo
absoluto, nao uma meta.**

- ate 300 linhas: alvo.
- 301-450 linhas: permitido; avaliar extracao por responsabilidade.
- 451-600 linhas: permitido com justificativa objetiva no relatorio da tarefa.
- acima de 600 linhas: proibido criar/aumentar sem validacao humana explicita.

Quebrar paginas grandes em `presentation/widgets/`.
