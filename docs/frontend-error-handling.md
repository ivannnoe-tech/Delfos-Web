# Tratamento de Erros no Frontend — delfos-web

Define como tratar erros de API, validação, rede e estados vazios.

## Tipos de erro

| Tipo | Tratamento esperado |
|---|---|
| Validação | mensagem próxima ao campo |
| Autenticação | redirecionar/solicitar login |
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

Toda tela que consome API deve considerar loading, empty, error, success e retry quando aplicável.

## Checklist

- [ ] Erro técnico não aparece cru para o usuário.
- [ ] `requestId` é preservado quando disponível.
- [ ] Existe opção de tentar novamente quando fizer sentido.
- [ ] Logs do navegador não expõem secrets ou payloads sensíveis.
