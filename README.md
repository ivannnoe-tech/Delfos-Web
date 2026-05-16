# delfos-web

Frontend do **Delfos Analytics** - aplicacao Flutter Web que atualmente consome a foundation administrativa/declarativa do `delfos-api`.

Estado atual: usa `API_URL` e headers temporarios (`DELFOS_ADMIN_KEY`, `DELFOS_TENANT_ID`, `DELFOS_ACTOR_ID`, `DELFOS_ACTOR_ROLE`) via `--dart-define`, lista catalogos foundation, inclui fontes de dados declarativas em `/catalog/connections`, credenciais protegidas em `/catalog/credentials`, De-Para declarativo em `/catalog/field-mappings`, builders declarativos de query/dashboard/report, Runtime Monitor Foundation com dry-run administrativo e demo-execute controlado em `/runtime/execution-requests` e consome previews demo. Nao ha login/JWT/OAuth real, dashboard/report runtime final, exportacao real, execucao real, conector real ou chamada direta para banco/API de cliente.

---

> Nota de organizacao: este diretorio deve ser publicado como repositorio proprio. A pasta raiz `Delfos_Analytics_Project` e apenas staging de documentacao/preparacao.

---

## Stack

- **Flutter** stable, minima 3.41
- **Dart** 3.5+
- **Riverpod** (state)
- **go_router** (rotas)
- **dio** (HTTP)
- **freezed** + **json_serializable** (preparados para codegen futuro; o codigo atual nao usa geracao obrigatoria)
- **fl_chart** + **graphic** (atras de `ChartRenderer`)
- **flutter_secure_storage** (preparado para auth futuro; sem login real atual)
- **intl** (PT-BR atual; EN/i18n completo planejado para etapa futura)

---

## Quick start

```bash
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:3000
```

`build_runner`, `freezed` e `json_serializable` permanecem como preparacao para codegen futuro. Eles nao sao requisito operacional enquanto o codigo nao tiver `part`, `*.g.dart`, `*.freezed.dart`, `@freezed` ou `JsonSerializable`.

Para consumir catalogos foundation localmente, configure tambem:

```bash
--dart-define=DELFOS_ADMIN_KEY=<admin-key-local>
--dart-define=DELFOS_TENANT_ID=<tenantId-local>
--dart-define=DELFOS_ACTOR_ID=<actorId-local>
--dart-define=DELFOS_ACTOR_ROLE=owner
```

Pre-requisito: o `delfos-api` deve estar rodando localmente.

Para o fluxo local validado no Windows com Flutter local em `.local-tools`, veja [`docs/local-development.md`](./docs/local-development.md).

Para um checkpoint curto do estado atual da foundation web (catalogos, previews
demo, responsividade e Design System Foundation), veja
[`docs/web-foundation-checkpoint.md`](./docs/web-foundation-checkpoint.md).

---

## Scripts uteis

```bash
flutter analyze
flutter test
flutter build web --release
```

E2E de navegador com Playwright (separado de `flutter test`, ferramenta Node propria):

```bash
npm install
npm run e2e:web:install-browsers
npm run e2e:web
```

O smoke E2E roda contra um build estatico do Flutter Web servido localmente, com placeholders
fake (`--dart-define`), sem producao e sem secrets reais. Detalhes em
[`docs/e2e-web-testing.md`](./docs/e2e-web-testing.md).

Testes em `integration_test/`, codegen via `build_runner` e build Wasm sao planejados/futuros. O alvo de build suportado agora e Flutter Web JS (`flutter build web`). Wasm ainda e experimental neste projeto por incompatibilidade atual com `flutter_secure_storage_web`.

---

## Antes de codar - leitura obrigatoria

Regras compartilhadas (canonicas no `delfos-api`):

1. `delfos-api/AGENTS.md`
2. `delfos-api/DESIGN.md`
3. `delfos-api/docs/architecture.md`
4. `delfos-api/docs/phase-1-scope.md`
5. `delfos-api/docs/components-strategy.md`
6. `delfos-api/docs/libraries-policy.md`

Especificas do front:

7. [`AGENTS.md`](./AGENTS.md)
8. [`docs/frontend-architecture.md`](./docs/frontend-architecture.md)
9. [`docs/design-system.md`](./docs/design-system.md)
10. [`docs/chart-renderer.md`](./docs/chart-renderer.md)

---

## Estrutura resumida atual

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
    |-- data_catalog/
    |-- report_definitions/
    |-- runtime/
    |-- connections/
    |-- credentials/
    `-- field_mappings/
```

Features como `auth`, report runtime/export real, `white_label` e `preferences` sao planejadas/futuras e nao devem ser criadas sem escopo aprovado. Detalhes em [`docs/frontend-architecture.md`](./docs/frontend-architecture.md).

---

## Regras inviolaveis

1. **Cores apenas via `tokens.dart`** - nada hardcoded.
2. **Rotas apenas via `go_router`** - nada de `Navigator.push` em features.
3. **Graficos apenas via `ChartRenderer`** - nada de `fl_chart` ou `graphic` direto em features.
4. **UI base apenas do Design System** em `lib/shared/widgets/` - nada de botao/card/input/modal solto em features.
5. **Estados obrigatorios** em telas com dados: `Loading`, `Empty`, `Error`, `Permission`.
6. **Tema claro e escuro** validados antes de PR.

---

## Repositorio irmao

Backend NestJS em [`delfos-api`](https://github.com/ivannoe-debug/delfos-api).

Contratos REST consumidos por este app: `delfos-api/docs/api-contracts.md`.

---

## Convencoes

- **Conventional Commits** - politica atual; o CI via GitHub Actions executa `flutter analyze`
  e `flutter test`, mais um workflow separado e opcional de E2E Playwright
  (`.github/workflows/web-e2e.yml`), ainda nao obrigatorio em branch protection. Antes de
  PR/entrega relevante, rode tambem `flutter build web --release` localmente. `commitlint` e
  ampliacao do pipeline permanecem planejados.
- **Idioma**: codigo em EN, docs e mensagens ao usuario em PT-BR
- **Branches**: `feat/`, `fix/`, `chore/`, `docs/` -> `develop` -> `main`

Ver [`CONTRIBUTING.md`](./CONTRIBUTING.md).

---

## Licenca

Proprietaria - All Rights Reserved. Ver [`LICENSE`](./LICENSE).
