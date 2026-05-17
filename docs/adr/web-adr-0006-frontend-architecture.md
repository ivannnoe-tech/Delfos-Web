# WEB-ADR-0006 - Frontend architecture (layered + 6 regras inviolaveis)

- **Status**: Accepted
- **Data**: 2026-05-17
- **Repositório**: delfos-web
- **Fase impactada**: Frontend foundation

---

## Contexto

O `delfos-web` ja opera com uma arquitetura de frontend consolidada — camadas
por feature, estado com Riverpod, roteamento com go_router e um conjunto de
regras visuais/estruturais aplicadas em revisao de PR. Essas decisoes vinham
documentadas em `AGENTS.md`, `CONTRIBUTING.md`, `README.md` e
`docs/frontend-architecture.md`, mas sem uma ADR que registrasse a decisao de
arquitetura como tal.

Esta ADR documenta a **realidade existente** — nao introduz mudanca. Decisoes
pontuais ja tem ADR propria: estado (WEB-ADR-0001), roteamento (WEB-ADR-0002),
HTTP client (WEB-ADR-0003), alvo de build (WEB-ADR-0004) e builders
declarativos (WEB-ADR-0005). Esta ADR consolida o desenho geral.

## Decisao

Adotar e manter, como arquitetura oficial do `delfos-web`:

1. **Estrutura em camadas por feature.** Cada feature em
   `lib/features/<nome>/` segue `data/ -> domain/ -> application/ ->
   presentation/` (DTOs/repositories -> entidades/value objects -> providers
   Riverpod -> paginas/widgets). `lib/core/` (config, router, theme, network,
   error, storage) e `lib/shared/` (Design System, charts, layout) suportam as
   features.
2. **Estado com Riverpod.** Estado, controllers e orquestracao de tela vivem
   em `application/`; widgets nao fazem chamadas HTTP diretas (WEB-ADR-0001).
3. **Roteamento com go_router.** Rotas declaradas em
   `lib/core/router/routes.dart` e registradas em `app_router.dart`; nenhum
   `Navigator.push` direto em features (WEB-ADR-0002).

E as **6 regras inviolaveis** verificadas em code review:

1. **Cores apenas via tokens** — `lib/core/theme/tokens.dart`; nada hardcoded.
2. **Rotas apenas via `go_router`** — sem `Navigator.push` em features.
3. **Graficos apenas via `ChartRenderer`** — features nunca importam
   `fl_chart` ou `graphic` direto.
4. **UI base apenas do Design System** — botao/card/input/modal/tabela/etc.
   vem de `lib/shared/widgets/`; nunca criados dentro de `features/`.
5. **Estados de dados obrigatorios** — toda tela com dados implementa, no
   minimo, `DelfosLoadingState`, `DelfosEmptyState`, `DelfosErrorState` e
   `DelfosPermissionState`.
6. **Tema claro e escuro** — ambos validados antes de cada PR.

## Alternativas consideradas

- **Arquitetura plana (sem camadas por feature)** - rejeitada: mistura UI,
  estado e acesso a dados num mesmo nivel, dificulta teste e revisao.
- **Regras apenas como convencao informal** - rejeitada: sem um registro
  unico, as regras divergiam entre `AGENTS.md`, `README.md` e `docs/`.
- **MVC/MVVM classico** - rejeitado: menos alinhado ao modelo reativo de
  Riverpod ja adotado.

## Consequencias

### Positivas

- Desenho de frontend previsivel, testavel e facil de revisar.
- As 6 regras ficam com um registro arquitetural unico e citavel.
- Onboarding de novos contribuidores/agentes fica mais direto.

### Negativas / trade-offs aceitos

- A estrutura em camadas adiciona algum boilerplate por feature.
- As regras inviolaveis exigem disciplina de revisao continua.

## Impactos

- Código: nenhuma mudanca — registra a arquitetura ja existente.
- Documentação: `AGENTS.md`, `CONTRIBUTING.md`, `README.md` e
  `docs/frontend-architecture.md` permanecem as fontes operacionais; esta ADR
  e o registro da decisao.
- Segurança/LGPD: regra 4 (Design System) e o tratamento sanitizado de erro
  reduzem risco de vazamento visual; sem impacto novo.
- Operação/Deploy: alvo de build coberto por WEB-ADR-0004; sem impacto novo.

## Critérios de revisão futura

Esta decisão deve ser revisada se:

- a foundation evoluir para runtime real (Fase 2) e exigir novas camadas;
- uma das 6 regras precisar ser flexibilizada com validacao humana explicita;
- o stack de estado ou roteamento mudar (revisaria WEB-ADR-0001/0002).

## Referências

- `AGENTS.md` (secoes 4, 6, 7, 8, 9, 10)
- `CONTRIBUTING.md` (secao 7)
- `docs/frontend-architecture.md`
- `docs/design-system.md`, `docs/widget-catalog.md`
- WEB-ADR-0001, WEB-ADR-0002, WEB-ADR-0003, WEB-ADR-0004, WEB-ADR-0005
