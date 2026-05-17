# Contributing — Delfos Analytics (delfos-web)

Este documento define como contribuir com o repositório `delfos-web` (Flutter Web).

A leitura de `AGENTS.md` deste repositório, do `delfos-api/AGENTS.md` (regras compartilhadas), do `DESIGN.md` (canônico em `delfos-api/`) e da `docs/` deste repo é obrigatória **antes** de qualquer mudança.

---

## 1. Pré-requisitos

- **Flutter** canal `stable`, versão mínima 3.41
- **Dart** 3.5+
- **Git** e acesso ao repositório privado no GitHub
- O `delfos-api` rodando localmente em `http://localhost:3000` (ver `delfos-api/CONTRIBUTING.md`)

Verificar:

```bash
flutter --version
flutter doctor -v
```

---

## 2. Setup local

```bash
git clone git@github.com:ivannoe-debug/delfos-web.git
cd delfos-web
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:3000
```

---

## 3. Idioma

- **Código** (classes, variáveis, comentários): inglês
- **Mensagens de commit**: inglês
- **Mensagens de erro voltadas ao usuário final**: português brasileiro. EN/i18n completo com pipeline ARB/l10n é planejado/futuro.
- **Documentação** (`docs/`, `README.md`, `AGENTS.md`): português brasileiro

---

## 4. Branches e Conventional Commits

Mesma política do `delfos-api`. Tipos: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

Escopos recomendados: `auth`, `dashboards`, `reports`, `connections`, `datasets`, `field_mappings`, `shared`, `theme`, `router`, `network`, `ci`, `docs`.

Exemplos:

```
feat(dashboards): add KPI mini-chart card
fix(network): handle 401 with refresh token retry
refactor(shared): extract DelfosFilterBar from dashboards page
docs(chart-renderer): document graphic adapter contract
```

### 4.1 Quando uma mudança exige ADR

Decisões de arquitetura são registradas como ADRs (Architecture Decision Records):

- **Decisões compartilhadas com o `delfos-api` (cross-repo)** — contratos de API, modelo de
  dados, fluxo de autenticação, política de execução — são registradas como ADRs em
  `delfos-api/docs/adr/`.
- **Decisões específicas de Flutter Web** — estrutura de features, padrão de estado/Riverpod,
  Design System, roteamento, tema — são registradas como ADRs neste repositório, em
  `docs/adr/`, sob o esquema **`WEB-ADR-NNNN`** (arquivo `web-adr-NNNN-kebab-case-titulo.md`).

Mudanças de contrato ou arquitetura que tocam **os dois repositórios** exigem uma ADR cross-repo
(registrada em `delfos-api/docs/adr/`, série `ADR-NNNN`), referenciada por ambos os lados quando
relevante.

O esquema `WEB-ADR-` evita colisão de números com a série `ADR-NNNN` do `delfos-api`. Detalhes e
índice em [`docs/adr/README.md`](./docs/adr/README.md).

---

## 5. Antes de abrir PR

```bash
flutter analyze
flutter test
flutter build web --release
```

CI minimo ja existe via GitHub Actions e executa `flutter analyze` e `flutter test`. Antes de
PR/entrega relevante, rode tambem `flutter build web --release` localmente enquanto build web nao
entra no CI completo.

---

## 6. Code generation

`freezed`, `json_serializable`, `riverpod_generator` e `build_runner` estão disponíveis como preparação futura. O código atual não exige geração obrigatória.

Quando o projeto voltar a usar `part`, `*.g.dart`, `*.freezed.dart`, `@freezed` ou `JsonSerializable`, rode `flutter pub run build_runner build --delete-conflicting-outputs` e versionar os arquivos gerados volta a ser obrigatório.

---

## 7. Regras invioláveis do front

Resumo do `AGENTS.md` deste repo (detalhes lá):

1. **Nada de cor hardcoded** fora de `lib/core/theme/tokens.dart`.
2. **Nada de `Navigator.push` direto** em features — sempre via `go_router`.
3. **Nada de import de `fl_chart` ou `graphic`** fora dos adapters em `lib/shared/charts/adapters/`.
4. **Nada de botão/card/input/modal/tabela criado dentro de `features/`** — sempre via Design System em `lib/shared/widgets/`.
5. **Toda tela com dados** prevê `DelfosLoadingState`, `DelfosEmptyState`, `DelfosErrorState`, `DelfosPermissionState`.
6. **Tema claro e escuro** testados antes de PR.

---

## 8. Code review

Toda PR exige pelo menos **1 aprovação humana**. O revisor verifica:

- segue `AGENTS.md` deste repo + `delfos-api/AGENTS.md`
- segue `DESIGN.md` (canônico em `delfos-api/`)
- nenhum import direto de lib de gráfico fora dos adapters
- features não criam widgets visuais que deveriam ser do Design System
- testes de widget cobrem estados (loading/empty/error/permission)
- responsividade preservada
