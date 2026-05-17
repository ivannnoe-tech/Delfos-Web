# Tratamento de Erros no Frontend — delfos-web

Define como tratar erros de API, validação, rede e estados vazios.

## Tipos de erro

| Tipo | Tratamento esperado |
|---|---|
| Validação | mensagem próxima ao campo |
| Autenticação | `[futuro — não implementado]` redirecionar/solicitar login; o fluxo de login real depende de JWT/OAuth no backend (Fase 2, bloqueada). Hoje a auth é o header temporário `x-delfos-admin-key` via `--dart-define`; não há tela de login e ela não deve ser criada sem escopo aprovado. |
| Autorização | explicar que a ação não está disponível |
| Rede | permitir tentar novamente |
| API externa | mensagem segura e requestId |
| Erro inesperado | feedback genérico + registro técnico |

## Modelo esperado da API

```json
{
  "code": "STRING_ESTAVEL",
  "message": "Mensagem segura",
  "details": {},
  "requestId": "correlation-id"
}
```

## Estados obrigatórios

Toda tela que consome API deve implementar no mínimo os 4 estados canônicos
(`loading`, `empty`, `error`, `permission`) e prever `retry` quando aplicável.
O estado `success` (`DelfosSuccessState`) é aplicado quando o contexto pede.
Ver `AGENTS.md` §9 e `docs/widget-catalog.md` §5.

## Checklist

- [ ] Erro técnico não aparece cru para o usuário.
- [ ] `requestId` é preservado quando disponível.
- [ ] Existe opção de tentar novamente quando fizer sentido.
- [ ] Logs do navegador não expõem secrets ou payloads sensíveis.
