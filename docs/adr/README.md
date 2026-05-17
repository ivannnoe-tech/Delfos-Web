# Architecture Decision Records - delfos-web

ADRs do frontend Flutter Web do Delfos Analytics.

## Esquema de numeracao: `WEB-ADR-NNNN`

As ADRs deste repositorio usam o prefixo **`WEB-ADR-`** (ex.: `WEB-ADR-0001`),
com nome de arquivo `web-adr-NNNN-kebab-case-titulo.md`.

Motivo: o `delfos-api` mantem sua propria serie de ADRs (`ADR-NNNN`). Sem o
prefixo, os numeros colidiriam entre os dois repositorios — por exemplo
"ADR-0003" significava `dio` aqui e `chart-renderer-abstraction` no
`delfos-api`. O esquema `WEB-ADR-` torna cada citacao inequivoca.

Regra cruzada de numeracao:

- **`WEB-ADR-NNNN`** (este repositorio, `docs/adr/`) — decisoes especificas de
  Flutter Web: estrutura de features, estado/Riverpod, roteamento, Design
  System, tema, alvo de build.
- **`ADR-NNNN`** (`delfos-api/docs/adr/`) — decisoes do backend e **decisoes
  cross-repo** que tocam os dois lados: contratos de API, modelo de dados,
  fluxo de autenticacao, politica de execucao, abstracao de bibliotecas
  compartilhadas (ex.: ChartRenderer). Citar a ADR `delfos-api` pelo seu ID
  original (`ADR-NNNN`), sem o prefixo `WEB-`.

## Convencoes

- Nome do arquivo: `web-adr-NNNN-kebab-case-titulo.md`
- Numeracao sequencial dentro do repositorio `delfos-web`
- Status: `Proposed`, `Accepted`, `Deprecated`, `Superseded by WEB-ADR-XXXX`
- Data em `YYYY-MM-DD`
- Template: [`web-adr-0000-template.md`](./web-adr-0000-template.md)

## Indice

| No | Titulo | Status |
|---|---|---|
| [WEB-ADR-0001](./web-adr-0001-web-state-management-riverpod.md) | Web state management with Riverpod | Accepted |
| [WEB-ADR-0002](./web-adr-0002-web-routing-go-router.md) | Web routing with go_router | Accepted |
| [WEB-ADR-0003](./web-adr-0003-web-http-client-dio.md) | Web HTTP client with dio | Accepted |
| [WEB-ADR-0004](./web-adr-0004-web-build-target-js.md) | Flutter Web JS as supported build target | Accepted |
| [WEB-ADR-0005](./web-adr-0005-web-builders-foundation-declarative.md) | Declarative builders foundation | Accepted |
| [WEB-ADR-0006](./web-adr-0006-frontend-architecture.md) | Frontend architecture (layered + 6 regras inviolaveis) | Accepted |

## Referencias cruzadas

- ChartRenderer e a abstracao sobre bibliotecas de grafico ja estao decididos
  no `delfos-api` em `delfos-api/docs/adr/adr-0003-chart-renderer-abstraction.md`
  — uma decisao cross-repo. Este repositorio nao duplica essa decisao; o
  contrato de uso no front esta em `docs/chart-renderer.md`.
