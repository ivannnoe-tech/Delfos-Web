# WEB-ADR-0003 - Web HTTP client with dio

- **Status**: Accepted
- **Data**: 2026-05-03
- **Repositório**: delfos-web
- **Fase impactada**: Frontend foundation

---

## Contexto

O `delfos-web` consome o `delfos-api` com headers temporarios de foundation, timeouts, tratamento
padronizado de erro e `requestId`/`correlationId` quando disponiveis. A arquitetura atual
centraliza network em `lib/core/network`.

## Decisao

Usar `dio` como client HTTP padrao. Features devem consumir repositories/clients locais que usam
a configuracao comum de network, sem criar clients HTTP paralelos.

## Alternativas consideradas

- **package:http puro** - simples, mas exige mais codigo manual para interceptors, timeout e erros.
- **Client por feature** - rejeitado porque duplicaria headers, erro e sanitizacao.
- **Chamada HTTP direta na UI** - rejeitada porque acopla apresentacao a infraestrutura.

## Consequencias

- Headers foundation e erros ficam centralizados.
- Futuro interceptor de auth pode ser adicionado no core network.
- O projeto deve evitar expor erro bruto ou payload sensivel em mensagens visiveis.

## Fora de escopo

- Implementar auth final.
- Adicionar retry global sem decisao.
- Consumir API, banco, arquivo ou fonte de cliente diretamente pelo web.
