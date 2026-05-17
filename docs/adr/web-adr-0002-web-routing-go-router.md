# WEB-ADR-0002 - Web routing with go_router

- **Status**: Accepted
- **Data**: 2026-05-03
- **Repositório**: delfos-web
- **Fase impactada**: Frontend foundation

---

## Contexto

O frontend precisa de rotas web nomeadas, URLs compartilhaveis, deep links para catalogos,
detalhes, preview demo e runtime monitor. A arquitetura atual centraliza rotas em
`lib/core/router`.

## Decisao

Usar `go_router` como roteador padrao do `delfos-web`. Rotas devem viver no core router e features
nao devem usar `Navigator.push` direto para fluxos de produto.

## Alternativas consideradas

- **Navigator 2.0 cru** - flexivel, mas aumenta boilerplate e risco de divergencia.
- **Beamer** - viavel, mas menos alinhado ao stack atual do projeto.
- **Navigator 1.0 imperativo** - insuficiente para URLs web e deep links governados.

## Consequencias

- Rotas ficam declarativas e mais faceis de revisar.
- Guards futuros de auth podem ser centralizados.
- Features precisam depender dos nomes/paths definidos no router, nao de navegacao local solta.

## Fora de escopo

- Implementar login/JWT/OAuth.
- Criar guards finais de permissao.
- Redesenhar toda a navegacao do shell.
