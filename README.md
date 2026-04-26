# delfos-web

Frontend do **Delfos Analytics** — aplicação Flutter Web que oferece a experiência analítica completa: dashboards, gráficos, KPIs e relatórios personalizados.

Consome o `delfos-api` via REST (JWT). O `delfos-api` é quem fala com as APIs custom de cada cliente.

---

> Nota de organização: este diretório deve ser publicado como repositório próprio. A pasta raiz `Delfos_Analytics_Project` é apenas staging de documentação/preparação.

---

## Stack

- **Flutter** stable, mínima 3.41
- **Dart** 3.5+
- **Riverpod** (state)
- **go_router** (rotas)
- **dio** (HTTP)
- **freezed** + **json_serializable** (DTOs imutáveis)
- **fl_chart** + **graphic** (atrás de `ChartRenderer`)
- **flutter_secure_storage** (token)
- **intl** (i18n; PT-BR ativo, EN preparado)

---

## Quick start

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_URL=http://localhost:3001
```

Pré-requisito: o `delfos-api` deve estar rodando localmente.

Para o fluxo local validado no Windows com Flutter local em `.local-tools`, veja [`docs/local-development.md`](./docs/local-development.md).

---

## Scripts úteis

```bash
flutter analyze                                    # lints
flutter test                                       # unit + widget
flutter test integration_test                      # integration
flutter build web --release                        # build de produção
flutter pub run build_runner watch --delete-conflicting-outputs   # codegen em watch
```

---

## Antes de codar — leitura obrigatória

Regras compartilhadas (canônicas no `delfos-api`):

1. `delfos-api/AGENTS.md`
2. `delfos-api/DESIGN.md`
3. `delfos-api/docs/architecture.md`
4. `delfos-api/docs/phase-1-scope.md`
5. `delfos-api/docs/components-strategy.md`
6. `delfos-api/docs/libraries-policy.md`

Específicas do front:

7. [`AGENTS.md`](./AGENTS.md)
8. [`docs/frontend-architecture.md`](./docs/frontend-architecture.md)
9. [`docs/design-system.md`](./docs/design-system.md)
10. [`docs/chart-renderer.md`](./docs/chart-renderer.md)

---

## Estrutura resumida

```
lib/
├── main.dart
├── bootstrap.dart
├── app.dart
├── core/
│   ├── config/
│   ├── router/                 # go_router + guards
│   ├── theme/                  # tokens do DESIGN.md
│   ├── network/                # dio + interceptors
│   ├── error/
│   ├── storage/
│   └── i18n/
├── shared/                     # ⭐ Design System Delfos
│   ├── widgets/                # DelfosButton, DelfosCard, ...
│   ├── charts/                 # ChartRenderer + adapters
│   ├── layout/                 # AppShell (sidebar + topbar)
│   └── extensions/
└── features/
    ├── auth/
    ├── tenants/
    ├── users/
    ├── permissions/
    ├── connections/
    ├── datasets/
    ├── field_mappings/
    ├── dashboards/             # DashboardBuilder
    ├── reports/                # ReportBuilder
    ├── white_label/
    └── preferences/
```

Detalhes em [`docs/frontend-architecture.md`](./docs/frontend-architecture.md).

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

- **Conventional Commits** — `commitlint` no CI
- **Idioma**: código em EN, docs e mensagens ao usuário em PT-BR
- **Branches**: `feat/`, `fix/`, `chore/`, `docs/` → `develop` → `main`

Ver [`CONTRIBUTING.md`](./CONTRIBUTING.md).

---

## Licença

Proprietária — All Rights Reserved. Ver [`LICENSE`](./LICENSE).
