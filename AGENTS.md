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

## 3. Estrutura obrigatória das features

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

## 4. Design System: nada de componente solto

`features/` **nunca** usa botão, card, input, modal, drawer, tabela, badge, breadcrumb, sidebar ou topbar criados localmente. Tudo vem de `lib/shared/widgets/` (Design System Delfos).

Se um widget novo é necessário em mais de uma tela, ele **nasce** em `lib/shared/widgets/`.

Catálogo completo em `docs/widget-catalog.md`.

---

## 5. Gráficos: sempre por trás do ChartRenderer

`features/` **nunca** importa `package:fl_chart/...` ou `package:graphic/...` diretamente.

Toda visualização passa pelo contrato em `lib/shared/charts/chart_renderer.dart`. Os adapters (`fl_chart_adapter.dart`, `graphic_adapter.dart`) são detalhe interno.

Detalhes em `docs/chart-renderer.md`.

---

## 6. Tema claro e escuro: obrigatórios desde o início

- Nenhuma cor hardcoded em widget de feature.
- Sempre via `Theme.of(context)` ou tokens em `lib/core/theme/tokens.dart`.
- Toda tela testada nos dois temas antes de PR.

---

## 7. Estados visuais obrigatórios

Toda tela com dados deve prever:

- `DelfosLoadingState`
- `DelfosEmptyState`
- `DelfosErrorState`
- `DelfosPermissionState`

Páginas que dependem de configuração externa (ex: conexão de cliente) devem prever também o estado **configuração incompleta**.

---

## 8. Roteamento

Toda rota é declarada em `lib/core/router/routes.dart` e registrada em `lib/core/router/app_router.dart`. Nenhum `Navigator.push` direto fora do router em features.

Guards (auth, tenant, permissão) ficam em `lib/core/router/guards.dart`.

---

## 9. Tamanho de arquivo

A regra do `delfos-api/AGENTS.md` se aplica também aqui:

- arquivos > 300 linhas devem ser avaliados
- arquivos > 500 linhas exigem refatoração ou justificativa documentada

Páginas grandes são quebradas em widgets em uma pasta `presentation/widgets/` da própria feature.

---

## 10. Definition of Done específico do front

Além do DoD global do `delfos-api/AGENTS.md`:

- passa `flutter analyze` sem warnings
- passa `flutter test` (unit + widget)
- testes de integração das jornadas críticas (login, dashboard, relatório) passam
- tema claro e escuro testados visualmente
- responsividade testada (breakpoints definidos em `docs/frontend-architecture.md`)
- nenhuma cor hardcoded fora de `tokens.dart`
- nenhum import direto de `fl_chart` ou `graphic` fora dos adapters
- nenhum componente visual de uso comum criado dentro de `features/`
