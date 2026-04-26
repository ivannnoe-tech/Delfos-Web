# AGENTS.md — Delfos Analytics (Web)

> Versão: 2.0
> Repositório: `delfos-web` (Flutter Web)
> A fonte canônica de regras vive no repositório `delfos-api`.

---

## 1. Onde estão as regras principais

Para regras compartilhadas entre os dois repositórios (princípios, proibições, segurança, política de bibliotecas, ADRs), ler **antes de qualquer implementação**:

- `delfos-api/AGENTS.md`
- `delfos-api/DESIGN.md`
- `delfos-api/docs/architecture.md`
- `delfos-api/docs/phase-1-scope.md`
- `delfos-api/docs/data-access-policy.md`
- `delfos-api/docs/components-strategy.md`
- `delfos-api/docs/libraries-policy.md`
- `delfos-api/docs/security-checklist.md`
- `.agents/skills/` quando a tarefa tiver skill específica

Os arquivos `AGENTS.md` e `DESIGN.md` deste repositório só adicionam regras **específicas de Flutter Web** sobre as do `delfos-api`.

---

## 2. Stack obrigatória deste repositório

- **Flutter** canal stable, versão mínima 3.41
- **Dart** 3.5+
- **Riverpod** para gerência de estado (`flutter_riverpod` + `riverpod_annotation`)
- **go_router** para rotas
- **dio** como HTTP client (com interceptors próprios)
- **fl_chart** + **graphic** atrás de `ChartRenderer`
- **freezed** + **json_serializable** para data classes e DTOs
- **flutter_secure_storage** para token de auth
- **intl** para i18n (PT-BR ativo, EN preparado)

Bibliotecas fora dessa lista exigem revisão via `delfos-api/prompts/library-review-prompt.md`.

---

## 3. Repo skills para Codex

Este repositório possui skills versionadas em `.agents/skills/`.

Use a skill mais específica quando a tarefa se encaixar em um destes fluxos:

| Skill | Quando usar |
|---|---|
| `delfos-web-execution-plan` | planejar telas, componentes, estados, contratos e validações antes de editar |
| `delfos-web-flutter-structure` | criar/reorganizar base Flutter Web, pastas, Riverpod, go_router, tema e testes |
| `delfos-web-design-system-review` | criar/revisar componentes, tokens, tema claro/escuro, layout e consistência visual |
| `delfos-web-chart-renderer-review` | criar/revisar ChartRenderer, adapters, KPI cards e gráficos |
| `delfos-web-responsive-ui-review` | revisar breakpoints, sidebar, topbar, grids, filtros, tabelas e modais |
| `delfos-web-api-integration-review` | criar/revisar clients HTTP, DTOs, mappers, repositories e tratamento de erro |
| `delfos-web-webapp-testing` | validar tela em navegador, console, tema claro/escuro, responsividade e jornadas |
| `delfos-web-ci-fix-review` | corrigir falhas de Flutter analyze/test/build e CI com causa raiz |

Regras:

- skills complementam este `AGENTS.md`; não substituem `docs/`.
- se a tarefa for grande, estrutural ou tocar várias telas/arquivos, comece com `delfos-web-execution-plan`.
- se a tarefa criar estrutura Flutter, use `delfos-web-flutter-structure`.
- se a tarefa mexer em UI compartilhada, use `delfos-web-design-system-review`.
- se a tarefa mexer em dashboards/gráficos, use `delfos-web-chart-renderer-review`.
- se a tarefa mexer em layout responsivo, use `delfos-web-responsive-ui-review`.
- se a tarefa consumir API, use `delfos-web-api-integration-review`.
- se a tarefa precisar validar tela renderizada, use `delfos-web-webapp-testing`.
- se houver erro de analyze/test/build/CI, use `delfos-web-ci-fix-review`.

---

## 4. Estrutura obrigatória das features

Toda feature segue o padrão `data → domain → application → presentation`:

```
features/<feature>/
  data/                # API clients, DTOs, repositórios
  domain/              # entidades imutáveis (freezed)
  application/         # providers Riverpod (state, controllers, notifiers)
  presentation/        # páginas e widgets específicos
```

Detalhes em `docs/frontend-architecture.md`.

---

## 5. Design System: nada de componente solto

`features/` **nunca** usa botão, card, input, modal, drawer, tabela, badge, breadcrumb, sidebar ou topbar criados localmente. Tudo vem de `lib/shared/widgets/` (Design System Delfos).

Se um widget novo é necessário em mais de uma tela, ele **nasce** em `lib/shared/widgets/`.

Catálogo completo em `docs/widget-catalog.md`.

---

## 6. Gráficos: sempre por trás do ChartRenderer

`features/` **nunca** importa `package:fl_chart/...` ou `package:graphic/...` diretamente.

Toda visualização passa pelo contrato em `lib/shared/charts/chart_renderer.dart`. Os adapters (`fl_chart_adapter.dart`, `graphic_adapter.dart`) são detalhe interno.

Detalhes em `docs/chart-renderer.md`.

---

## 7. Tema claro e escuro: obrigatórios desde o início

- Nenhuma cor hardcoded em widget de feature.
- Sempre via `Theme.of(context)` ou tokens em `lib/core/theme/tokens.dart`.
- Toda tela testada nos dois temas antes de PR.

---

## 8. Estados visuais obrigatórios

Toda tela com dados deve prever:

- `DelfosLoadingState`
- `DelfosEmptyState`
- `DelfosErrorState`
- `DelfosPermissionState`

Páginas que dependem de configuração externa (ex: conexão de cliente) devem prever também o estado **configuração incompleta**.

---

## 9. Roteamento

Toda rota é declarada em `lib/core/router/routes.dart` e registrada em `lib/core/router/app_router.dart`. Nenhum `Navigator.push` direto fora do router em features.

Guards (auth, tenant, permissão) ficam em `lib/core/router/guards.dart`.

---

## 10. Tamanho de arquivo

A regra do `delfos-api/AGENTS.md` se aplica também aqui:

- arquivos > 300 linhas devem ser avaliados
- arquivos > 500 linhas exigem refatoração ou justificativa documentada

Páginas grandes são quebradas em widgets em uma pasta `presentation/widgets/` da própria feature.

---

## 11. Definition of Done específico do front

Além do DoD global do `delfos-api/AGENTS.md`:

- passa `flutter analyze` sem warnings
- passa `flutter test` (unit + widget)
- testes de integração das jornadas críticas (login, dashboard, relatório) passam
- tema claro e escuro testados visualmente
- responsividade testada (breakpoints definidos em `docs/frontend-architecture.md`)
- nenhuma cor hardcoded fora de `tokens.dart`
- nenhum import direto de `fl_chart` ou `graphic` fora dos adapters
- nenhum componente visual de uso comum criado dentro de `features/`
