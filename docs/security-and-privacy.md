# Seguranca e Privacidade — delfos-web

> Documento complementar a `delfos-api/docs/security-lgpd.md`, que e a
> referencia canonica de LGPD e seguranca do projeto. Este documento adiciona
> regras especificas do frontend Flutter Web.

## Referencia canonica

Para politica completa de LGPD, isolamento multitenant, auditoria e dados
proibidos, ver `delfos-api/docs/security-lgpd.md`.

## Regras frontend-especificas

1. **Sem PII em console/logs** — nunca logar email, nome completo, telefone ou
   documento em `debugPrint`, `print` ou console do navegador.
2. **Sem dados sensiveis em localStorage** — tokens futuros de auth devem usar
   `flutter_secure_storage`, nunca `SharedPreferences` ou `window.localStorage`
   sem criptografia.
3. **Sem credenciais em URLs** — nenhum token, apiKey ou segredo em query
   parameters ou path segments.
4. **Sanitizar mensagens de erro** — erros exibidos ao usuario nao devem conter
   stack traces, IDs internos de banco ou detalhes de implementacao.
5. **tenantId como fronteira** — toda requisicao ao backend carrega `tenantId`;
   o frontend nunca deve exibir dados de outro tenant.
6. **Mascarar previews** — campos marcados como sensiveis pelo backend devem
   ser exibidos mascarados (ex.: `****1234`).

## Relacionado

- [`delfos-api/docs/security-lgpd.md`](../../delfos-api/docs/security-lgpd.md)
- [`delfos-api/docs/security-checklist.md`](../../delfos-api/docs/security-checklist.md)
- [`delfos-api/docs/data-access-policy.md`](../../delfos-api/docs/data-access-policy.md)
