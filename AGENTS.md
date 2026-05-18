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
- `delfos-api/docs/phase-2-vision.md`
- `delfos-api/docs/adr/adr-0024-phase-1-and-phase-2-definition.md`
- `delfos-api/docs/data-access-policy.md`
- `delfos-api/docs/components-strategy.md`
- `delfos-api/docs/libraries-policy.md`
- `delfos-api/docs/security-checklist.md`
- `.agents/skills/` quando a tarefa tiver skill específica

Os arquivos `AGENTS.md` e `DESIGN.md` deste repositório só adicionam regras **específicas de Flutter Web** sobre as do `delfos-api`. Em caso de divergência, prevalecem as regras de `delfos-api/AGENTS.md`.

---

## 2. Stack obrigatória deste repositório

- **Flutter** canal stable, versão mínima 3.41
- **Dart** 3.5+
- **Riverpod** para gerência de estado (`flutter_riverpod` + `riverpod_annotation`)
- **go_router** para rotas
- **dio** como HTTP client (com interceptors próprios)
- **fl_chart** + **graphic** atrás de `ChartRenderer`
- **freezed** + **json_serializable** preparados para codegen futuro; não são obrigatórios no código atual
- **flutter_secure_storage** preparado para auth futuro; sem login/token real atual
- **intl** disponível; PT-BR atual e EN/i18n completo planejado para etapa futura

Bibliotecas fora dessa lista exigem revisão via `delfos-api/prompts/library-review-prompt.md`.

---

## 3. Repo skills para Codex

Este repositório possui skills versionadas em `.agents/skills/`.

Use a skill mais específica quando a tarefa se encaixar em um destes fluxos:

| Skill | Quando usar |
|---|---|
| `execution-plan` | planejar telas, componentes, estados, contratos e validações antes de editar |
| `flutter-structure` | criar/reorganizar base Flutter Web, pastas, Riverpod, go_router, tema e testes |
| `design-system-review` | criar/revisar componentes, tokens, tema claro/escuro, layout e consistência visual |
| `chart-renderer-review` | criar/revisar ChartRenderer, adapters, KPI cards e gráficos |
| `responsive-ui-review` | revisar breakpoints, sidebar, topbar, grids, filtros, tabelas e modais |
| `api-integration-review` | criar/revisar clients HTTP, DTOs, mappers, repositories e tratamento de erro |
| `webapp-testing` | validar tela em navegador, console, tema claro/escuro, responsividade e jornadas |
| `ci-fix-review` | corrigir falhas de Flutter analyze/test/build e, quando houver CI configurado, falhas de workflow |

Regras:

- skills complementam este `AGENTS.md`; não substituem `docs/`.
- se a tarefa for grande, estrutural ou tocar várias telas/arquivos, comece com `execution-plan`.
- se a tarefa criar estrutura Flutter, use `flutter-structure`.
- se a tarefa mexer em UI compartilhada, use `design-system-review`.
- se a tarefa mexer em dashboards/gráficos, use `chart-renderer-review`.
- se a tarefa mexer em layout responsivo, use `responsive-ui-review`.
- se a tarefa consumir API, use `api-integration-review`.
- se a tarefa precisar validar tela renderizada, use `webapp-testing`.
- se houver erro de analyze/test/build ou CI futuro, use `ci-fix-review`.

---

## 4. Estrutura obrigatória das features

Toda feature segue o padrão `data → domain → application → presentation`:

```
features/<feature>/
  data/                # API clients, DTOs, repositórios
  domain/              # entidades e value objects; codegen futuro quando aprovado
  application/         # providers Riverpod (state, controllers, notifiers)
  presentation/        # páginas e widgets específicos
```

Detalhes em `docs/frontend-architecture.md`.

---

## 5. Estado atual da UI

> Após a **Execution Phase** a interface é uma foundation premium declarativa —
> Design System consolidado, builders interativos, UX semântica/explainability/
> template e premium states. Tudo permanece **metadata-only / Phase 1 safe**:
> nenhuma execução real, runtime real, SQL, dispatch, decrypt, IA ou template
> engine. Checkpoint consolidado: `docs/web-execution-phase-checkpoint.md`.

### Telas e features implementadas

| Feature | Tela / Caminho | Status |
|---|---|---|
| home | `features/home/` | Implementado — Catalog Hub com health summary governado |
| api_status | `features/api_status/` | Implementado — healthcheck da API |
| data_catalog / datasets | `features/data_catalog/` | Implementado — lista, busca, filtro, painel de detalhe |
| data_catalog / query_definitions | `features/data_catalog/` | Implementado — catálogo + builder declarativo em abas + preview demo |
| data_catalog / dashboard_definitions | `features/data_catalog/` | Implementado — catálogo + builder declarativo em abas + preview demo |
| report_definitions | `features/report_definitions/` | Implementado — catálogo + builder declarativo |
| templates | `features/templates/` | Implementado — Template UX (readiness/preview/badges/domínio); seções compostas nos detail panels |
| semantic_models | `features/semantic_models/` | Implementado — Camada Semântica declarativa com editor aninhado editável de measures, dimensions e glossário (drawer de 5 abas: Identidade, Measures, Dimensões, Glossário, Governança); metadata-only, sem semantic engine real |
| runtime | `features/runtime/` | Implementado — Runtime Monitor Foundation (dry-run, demo-execute; sem conector real) |
| connections | `features/connections/` | Implementado — catálogo de fontes de dados declarativas |
| credentials | `features/credentials/` | Implementado — catálogo de credenciais protegidas (referências, nunca o segredo) |
| field_mappings | `features/field_mappings/` | Implementado — catálogo De-Para de campos declarativo |

> Todas as features acima são declarativas/administrativas — não há execução
> real de conector, query ou chamada a banco/API de cliente.

### Camadas compartilhadas da Execution Phase (não recriar)

Estas famílias de widgets já existem em `lib/shared/widgets/` — agentes **não
devem recriá-las**; evoluir as existentes:

- `semantic/` — governança, qualidade semântica, lineage declarativa, badges.
- `explainability/` — trust checklist, review readiness, risco, relacionamentos.
- `template/` — readiness, preview, badges, domínio, blocos reutilizáveis.
- `states/` — premium empty, filtered-empty, phase-safe notice, future-ready,
  onboarding hint, catalog skeleton, permission explanation.
- Theme toggle (light/dark) via `themeModeProvider` + topbar — já existe.

> Nota: `OnboardingHintCard`, `FutureReadyState` e `PermissionExplanationState`
> existem e estão exportados, mas ainda não foram aplicados em telas — reservados
> para uma iteração de UX dedicada. Não recriar; aplicar quando houver ponto
> seguro e validação visual.

### Não implementado ainda

**Não criar sem autorização explícita:**

- Tela de login / autenticação real (depende de JWT real no backend)
- Dashboard runtime (renderização real de widgets com dados reais)
- Report runtime / execução real de relatório / exportação real
- White label / configurações de empresa
- Preferências de usuário
- IA real, semantic/lineage/template engine real, connector dispatch real

---

## 6. Design System: nada de componente solto

`features/` **nunca** usa botão, card, input, modal, drawer, tabela, badge, breadcrumb, sidebar ou topbar criados localmente. Tudo vem de `lib/shared/widgets/` (Design System Delfos).

Se um widget novo é necessário em mais de uma tela, ele **nasce** em `lib/shared/widgets/`.

Catálogo completo em `docs/widget-catalog.md`.

**Baseline Visual v1.0 obrigatório.** Toda tela nova ou alteração visual
relevante deve seguir o **Baseline Visual v1.0** descrito em
`docs/layout-base-reference.md` — baseline oficial, promovido de v0.1 para
v1.0 em 2026-05-16; o refinamento premium fino segue como evolução pós-v1.0
via tokens. Tela freestyle — fora do padrão de shell, grid e Design
System — **exige validação humana explícita**. Alteração profunda do padrão
visual premium é stop condition (ver seção 13).

---

## 7. Gráficos: sempre por trás do ChartRenderer

`features/` **nunca** importa `package:fl_chart/...` ou `package:graphic/...` diretamente.

Toda visualização passa pelo contrato em `lib/shared/charts/chart_renderer.dart`. Os adapters (`fl_chart_adapter.dart`, `graphic_adapter.dart`) são detalhe interno.

Detalhes em `docs/chart-renderer.md`.

---

## 8. Tema claro e escuro: obrigatórios desde o início

- Nenhuma cor hardcoded em widget de feature.
- Sempre via `Theme.of(context)` ou tokens em `lib/core/theme/tokens.dart`.
- Toda tela testada nos dois temas antes de PR.

---

## 9. Estados visuais obrigatórios

**Mínimo obrigatório por tela de dados — 4 estados:** toda tela que consome
dados deve implementar `loading`, `empty`, `error` e `permission`. Esses
quatro são o piso inviolável (igual ao descrito em `CLAUDE.md`, `README.md` e
`CONTRIBUTING.md`):

- `loading` — `DelfosLoadingState`
- `empty` — `DelfosEmptyState`
- `error` — `DelfosErrorState`
- `permission` — `DelfosPermissionState`

**Existem 6 widgets de estado compartilhados** em
`lib/shared/widgets/delfos_states.dart` — os 4 obrigatórios acima mais dois
adicionais, aplicados quando o contexto pede:

- `success` — `DelfosSuccessState`: estado oficial de sucesso (ex.: resultado
  de preview/demo-execute concluído).
- `configuração incompleta` — `DelfosConfigurationState`: para páginas que
  dependem de configuração externa (ex.: conexão de cliente).

Resumo: **4 estados são o mínimo obrigatório por tela de dados; 6 widgets de
estado compartilhados existem** (os 4 + `DelfosSuccessState` +
`DelfosConfigurationState`). Catálogo em `docs/widget-catalog.md` §5;
descrição visual em `docs/design-system.md` §6.

---

## 10. Roteamento

Toda rota é declarada em `lib/core/router/routes.dart` e registrada em `lib/core/router/app_router.dart`. Nenhum `Navigator.push` direto fora do router em features.

Guards (auth, tenant, permissão) ficam em `lib/core/router/guards.dart`.

---

## 11. Tamanho de arquivo

Regra oficial — fonte canônica: `delfos-api/docs/quality-checklist.md` §0.1. **600 linhas é o
limite máximo absoluto, não uma meta.**

- **Até 300 linhas**: alvo. Manter arquivos pequenos e coesos.
- **301–450 linhas**: permitido; avaliar divisão natural por responsabilidade.
- **451–600 linhas**: permitido somente com justificativa objetiva no relatório final da tarefa.
- **Acima de 600 linhas**: proibido criar ou aumentar arquivo sem validação humana explícita — o
  agent deve parar e pedir validação humana.
- Arquivo já acima de 600 linhas: não adicionar mais lógica; propor extração/refatoração incremental.
- O relatório final de qualquer tarefa lista e justifica arquivos acima de 450 linhas.

Preferir sempre criar widgets, componentes e providers menores. Páginas grandes são quebradas em
widgets em uma pasta `presentation/widgets/` da própria feature.

---

## 12. Definition of Done específico do front

Além do DoD global do `delfos-api/AGENTS.md`:

- passa `flutter analyze` sem warnings
- passa `flutter test` (unit + widget)
- testes de integração são planejados/futuros; no estado atual, passam os testes unit/widget existentes
- tema claro e escuro testados visualmente
- responsividade testada (breakpoints definidos em `docs/frontend-architecture.md`)
- nenhuma cor hardcoded fora de `tokens.dart`
- nenhum import direto de `fl_chart` ou `graphic` fora dos adapters
- nenhum componente visual de uso comum criado dentro de `features/`

---

## 13. Stop conditions e prontidão agent-ready

As **stop conditions** canônicas vivem em `delfos-api/AGENTS.md` seção 9. Um agente que trabalha
no `delfos-web` **deve parar e pedir validação humana** nas mesmas situações, em especial quando
precisar:

- ultrapassar **600 linhas** em um arquivo (ver regra de tamanho, seção 11);
- alterar contratos consumidos da API ou contratos públicos;
- mexer em secrets, credenciais, tokens ou storage seguro;
- promover uma ADR `Proposed` para `Accepted`;
- encontrar divergência entre ADR, `AGENTS.md` e código;
- não conseguir validar `flutter analyze` / `flutter test` / `flutter build web`;
- remover arquivo ou executar ação destrutiva.

Os **critérios de entrada para a camada agent-ready** são definidos em `delfos-api/AGENTS.md`
seção 10 e valem para os dois repositórios.
