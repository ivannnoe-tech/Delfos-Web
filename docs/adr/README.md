# Architecture Decision Records - delfos-web

ADRs do frontend Flutter Web do Delfos Analytics.

## Convencoes

- Nome do arquivo: `adr-NNNN-kebab-case-titulo.md`
- Numeracao sequencial dentro do repositorio `delfos-web`
- Status: `Proposed`, `Accepted`, `Deprecated`, `Superseded by ADR-XXXX`
- Data em `YYYY-MM-DD`

## Indice

| No | Titulo | Status |
|---|---|---|
| [0001](./adr-0001-web-state-management-riverpod.md) | Web state management with Riverpod | Accepted |
| [0002](./adr-0002-web-routing-go-router.md) | Web routing with go_router | Accepted |
| [0003](./adr-0003-web-http-client-dio.md) | Web HTTP client with dio | Accepted |
| [0004](./adr-0004-web-build-target-js.md) | Flutter Web JS as supported build target | Accepted |
| [0005](./adr-0005-web-builders-foundation-declarative.md) | Declarative builders foundation | Accepted |

## Referencias cruzadas

- ChartRenderer e a abstracao sobre bibliotecas de grafico ja estao decididos em
  `delfos-api/docs/adr/adr-0003-chart-renderer-abstraction.md`. Este repositorio nao duplica essa
  decisao.
