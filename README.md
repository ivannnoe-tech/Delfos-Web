# delfos-web

Frontend do **Delfos Analytics** — aplicação Flutter Web que atualmente consome a foundation administrativa/declarativa do `delfos-api`.

## Estado atual

O app usa `API_URL` e headers temporários (`DELFOS_ADMIN_KEY`, `DELFOS_TENANT_ID`, `DELFOS_ACTOR_ID`, `DELFOS_ACTOR_ROLE`) via `--dart-define` e consome a foundation administrativa/declarativa do `delfos-api`.

Após a **Execution Phase** a UX é uma foundation premium declarativa — toda metadata-only, sem runtime real. Resumo consolidado em [`docs/web-execution-phase-checkpoint.md`](./docs/web-execution-phase-checkpoint.md).

- Catálogos declarativos: datasets, queries, dashboards, relatórios, conexões, credenciais, De-Para.
- Camada Semântica declarativa (`/catalog/semantic-models`) — modelos semânticos com editor aninhado editável de measures, dimensions e glossário (formulário em drawer de 5 abas); metadata-only, declarativo, sem semantic engine real.
- Catalog Hub (`/`) com health summary governado.
- Builders declarativos interativos (drawers em abas) de query, dashboard e report — composição declarativa, sem execução real.
- Semantic Foundation UX, Explainability UX e Template UX nos painéis de detalhe (governança, qualidade semântica, lineage declarativa, trust/readiness, preview e prontidão de template).
- Premium States: skeleton de loading, empty/filtered-empty, error, permission e notices phase-safe.
- Runtime Monitor Foundation com dry-run administrativo e demo-execute controlado em `/runtime/execution-requests`.
- Design System consolidado (`lib/shared/widgets/`), tema claro/escuro com toggle no topbar.

**Não implementado** (foundation-phase): login/JWT/OAuth real, runtime real de dashboard/report, renderização de widgets com dados reais, exportação real, execução real de query/SQL runtime, IA real, semantic/lineage/template engine real, connector dispatch real ou chamada direta para banco/API de cliente.

---

> Nota de organização: este diretório deve ser publicado como repositório próprio. A pasta raiz `Delfos_Analytics_Project` é apenas staging de documentação/preparação.

---

## Stack

- **Flutter** stable, mínima 3.41
- **Dart** 3.5+
- **Riverpod** (state)
- **go_router** (rotas)
- **dio** (HTTP)
- **freezed** + **json_serializable** (preparados para codegen futuro; o código atual não usa geração obrigatória)
- **fl_chart** + **graphic** (atrás de `ChartRenderer`)
- **flutter_secure_storage** (preparado para auth futuro; sem login real atual)
- **intl** (PT-BR atual; EN/i18n completo planejado para etapa futura)

---

## Quick start

```bash
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:3000
```

`build_runner`, `freezed` e `json_serializable` permanecem como preparação para codegen futuro. Eles não são requisito operacional enquanto o código não tiver `part`, `*.g.dart`, `*.freezed.dart`, `@freezed` ou `JsonSerializable`.

Para consumir catálogos foundation localmente, configure também:

```bash
--dart-define=DELFOS_ADMIN_KEY=<admin-key-local>
--dart-define=DELFOS_TENANT_ID=<tenantId-local>
--dart-define=DELFOS_ACTOR_ID=<actorId-local>
--dart-define=DELFOS_ACTOR_ROLE=owner
```

Pré-requisito: o `delfos-api` deve estar rodando localmente.

Para o fluxo local validado no Windows com Flutter local em `.local-tools`, veja [`docs/local-development.md`](./docs/local-development.md).

Para o checkpoint consolidado da Execution Phase (fases concluídas, garantias
Phase 1 safe, validação e dívidas conhecidas), veja
[`docs/web-execution-phase-checkpoint.md`](./docs/web-execution-phase-checkpoint.md).
O checkpoint anterior da foundation permanece como registro histórico em
[`docs/web-foundation-checkpoint.md`](./docs/web-foundation-checkpoint.md).

---

## Scripts úteis

```bash
flutter analyze
flutter test
flutter build web --release
```

E2E de navegador com Playwright (separado de `flutter test`, ferramenta Node própria):

```bash
npm install
npm run e2e:web:install-browsers
npm run e2e:web
```

O smoke E2E roda contra um build estático do Flutter Web servido localmente, com placeholders
fake (`--dart-define`), sem produção e sem secrets reais. Detalhes em
[`docs/e2e-web-testing.md`](./docs/e2e-web-testing.md).

Testes em `integration_test/`, codegen via `build_runner` e build Wasm são planejados/futuros. O alvo de build suportado agora é Flutter Web JS (`flutter build web`). Wasm ainda é experimental neste projeto por incompatibilidade atual com `flutter_secure_storage_web`.

---

## Antes de codar — leitura obrigatória

Regras compartilhadas (canônicas no `delfos-api`):

1. `delfos-api/AGENTS.md`
2. `delfos-api/DESIGN.md`
3. `delfos-api/docs/architecture.md`
4. `delfos-api/docs/phase-1-scope.md`
5. `delfos-api/docs/components-strategy.md`
6. `delfos-api/docs/libraries-policy.md`
7. `delfos-api/docs/phase-2-vision.md`
8. `delfos-api/docs/adr/adr-0024-phase-1-and-phase-2-definition.md`

Específicas do front:

9. [`AGENTS.md`](./AGENTS.md)
10. [`docs/frontend-architecture.md`](./docs/frontend-architecture.md)
11. [`docs/design-system.md`](./docs/design-system.md)
12. [`docs/chart-renderer.md`](./docs/chart-renderer.md)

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

Features como `auth`, report runtime/export real, `white_label` e `preferences` são planejadas/futuras e não devem ser criadas sem escopo aprovado. Detalhes em [`docs/frontend-architecture.md`](./docs/frontend-architecture.md).

### O que NÃO existe (foundation-phase)

Os builders declarativos interativos, a UX semântica/explainability/template e os
premium states **existem** (ver "Estado atual"). O que permanece **fora de escopo**
da Fase 1:

- Login/auth real (JWT, OAuth, bcrypt) — planejado, não iniciado
- Runtime real de dashboard/report — renderização de widgets com dados reais
- Report runtime / exportação real (PDF/Excel/CSV)
- Execução real de query, SQL runtime ou dados de clientes
- IA real, semantic engine real, lineage engine real, template engine real
- Connector dispatch real / integração real com `delfos-connectors`
- White-label, preferências de usuário

---

## Regras invioláveis

1. **Cores apenas via `tokens.dart`** — nada hardcoded.
2. **Rotas apenas via `go_router`** — nada de `Navigator.push` em features.
3. **Gráficos apenas via `ChartRenderer`** — nada de `fl_chart` ou `graphic` direto em features.
4. **UI base apenas do Design System** em `lib/shared/widgets/` — nada de botão/card/input/modal solto em features.
5. **Estados obrigatórios** em telas com dados: `Loading`, `Empty`, `Error`, `Permission`.
6. **Tema claro e escuro** validados antes de PR.

---

## Repositório irmão

Backend NestJS em [`delfos-api`](https://github.com/ivannoe-debug/delfos-api).

Contratos REST consumidos por este app: `delfos-api/docs/api-contracts.md`.

---

## Convenções

- **Conventional Commits** — política atual; o CI via GitHub Actions executa `flutter analyze`
  e `flutter test`, mais um workflow separado e opcional de E2E Playwright
  (`.github/workflows/web-e2e.yml`), ainda não obrigatório em branch protection. Antes de
  PR/entrega relevante, rode também `flutter build web --release` localmente. `commitlint` já roda no CI como job dedicado em PRs (ver `.github/workflows/ci.yml`).
  Ampliação do pipeline (ex.: `flutter build web` no CI) permanece planejada.
- **Idioma**: código em EN, docs e mensagens ao usuário em PT-BR
- **Branches**: `feat/`, `fix/`, `chore/`, `docs/` -> `main` (não há branch `develop` em uso)

Ver [`CONTRIBUTING.md`](./CONTRIBUTING.md).

---

## Licença

Proprietária — All Rights Reserved. Ver [`LICENSE`](./LICENSE).
