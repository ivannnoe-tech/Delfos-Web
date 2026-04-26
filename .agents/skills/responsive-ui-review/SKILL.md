---
name: delfos-web-responsive-ui-review
description: "Revise responsividade Flutter Web: breakpoints, mobile/tablet/desktop/wide, sidebar, topbar, grids, tabelas, filtros e modais."
---

# Skill — Responsividade e Layout Web

Use esta skill quando a tarefa envolver adaptação de tela, grid, sidebar, topbar, tabela, modal, filtro, toolbar, página de dashboard ou comportamento em larguras diferentes.

## Quando não usar

Não use para regra de negócio, HTTP ou modelagem de contrato. Para UI compartilhada, combine com `delfos-web-design-system-review`.

## Leitura obrigatória antes de agir

- `AGENTS.md`
- `DESIGN.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`

## Breakpoints de referência

```text
mobile:  < 640
tablet:  640–1023
desktop: 1024–1439
wide:    >= 1440
```

## Fluxo obrigatório

1. Identificar os breakpoints afetados.
2. Definir comportamento de sidebar/topbar/filtros/cards/tabelas antes de codar.
3. Validar overflow, scroll e truncamento de textos.
4. Garantir acesso às ações críticas em telas menores.
5. Validar loading, empty e error também nos breakpoints.
6. Conferir claro/escuro após ajustes de layout.

## Regras obrigatórias

- Não usar largura fixa sem justificativa.
- Não esconder ação crítica em mobile sem alternativa.
- Tabelas precisam de estratégia para telas menores.
- Filtros devem se adaptar sem quebrar alinhamento.
- Cards devem usar grid responsivo.
- Sidebar e topbar devem preservar navegação e contexto.
- Modais precisam de altura/largura máxima e rolagem segura.
- Textos longos devem ter overflow planejado.
- Tooltips não devem ser o único meio de entender uma ação.

## Estratégias recomendadas

- `LayoutBuilder` para decisões locais.
- Tokens de breakpoint em `core/theme`.
- `Wrap` para grupos de filtros/botões.
- Grid responsivo para cards.
- Scroll horizontal controlado para tabelas complexas.
- Densidade visual adaptável em dashboards.

## Checklist

- A tela funciona em mobile, tablet, desktop e wide?
- Sidebar/topbar mantêm altura e alinhamento consistentes?
- Filtros não quebram o layout?
- Cards mantêm leitura boa?
- Tabelas continuam utilizáveis?
- Gráficos ajustam legenda, labels e altura?
- Estados loading/empty/error também são responsivos?

## Saída esperada

- breakpoints validados;
- problemas de overflow corrigidos/encontrados;
- comportamento de sidebar/topbar/filtros;
- pendências visuais por viewport.
