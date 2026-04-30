# Build e Release — delfos-web

Define o fluxo base de build, validação e release do frontend.

## Objetivo

Publicar o Flutter Web com previsibilidade, qualidade visual, responsividade e compatibilidade com contratos do `delfos-api`.

## Validações antes de release

Quando os comandos existirem:

```bash
flutter analyze
flutter test
flutter build web
```

Também validar rotas principais, shell/layout base, estados loading/empty/error/success, responsividade, acessibilidade mínima e consumo de contratos da API.

O alvo suportado no estado atual é Flutter Web JS. Wasm permanece planejado/futuro e experimental neste projeto por incompatibilidade atual com `flutter_secure_storage_web`.

## Configuração por ambiente

Não hardcodar URL de produção, tokens, tenant, dados de cliente ou credenciais.

## Checklist

- [ ] `AGENTS.md` e `DESIGN.md` respeitados.
- [ ] `docs/frontend-architecture.md` respeitado.
- [ ] Design system aplicado.
- [ ] ChartRenderer usado para gráficos.
- [ ] Sem componente pago/restritivo sem revisão.
- [ ] API contracts compatíveis com `delfos-api`.
- [ ] Build gerado com sucesso.
