# Prompt — Revisão de UI/UX (delfos-web)

Revise a tela ou componente do `delfos-web` (Flutter Web) seguindo o Design System do Delfos.

---

## Fontes obrigatórias

Canônicas no repositório `delfos-api` (referência textual cross-repo, não link relativo):

- `delfos-api/DESIGN.md`
- `delfos-api/docs/components-strategy.md`

Locais a este repositório (`delfos-web`):

- [`docs/design-system.md`](../docs/design-system.md)
- [`docs/widget-catalog.md`](../docs/widget-catalog.md)
- [`docs/frontend-architecture.md`](../docs/frontend-architecture.md)
- [`DESIGN.md`](../DESIGN.md) — regras visuais específicas de Flutter Web

> Observação: `DESIGN.md` e `components-strategy.md` canônicos vivem no repositório
> `delfos-api`. O `delfos-web/DESIGN.md` apenas adiciona regras específicas de Flutter Web.

---

## Verificar

- Usa componentes compartilhados de `lib/shared/widgets/`?
- Tem hierarquia visual clara?
- Funciona em tema claro e escuro?
- Não usa cor hardcoded (apenas tokens de `lib/core/theme/tokens.dart`)?
- Estados loading/empty/error/permission/success estão previstos?
- Responsividade está adequada aos breakpoints definidos?
- Botões têm hierarquia correta?
- Tabelas e gráficos têm legenda, unidade e contexto?
- A tela está limpa ou carregada demais?
- A experiência é consistente com o restante do produto?

---

## Saída esperada

- diagnóstico visual
- problemas de UX
- ajustes concretos
- sugestões de microcopy
- veredito: aprovado / ajustar / refazer
