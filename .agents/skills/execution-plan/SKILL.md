---
name: delfos-web-execution-plan
description: "Planeje tarefas do delfos-web antes de editar código: escopo, telas, componentes, estados, responsividade, contratos e validações."
---

# Skill — Plano de execução do delfos-web

Use esta skill antes de tarefas estruturais, criação de telas, refatorações, ChartRenderer, Design System, integração com API ou mudanças que afetem várias features.

## Quando não usar

Não use para correções triviais de texto, ajustes pequenos de copy ou perguntas conceituais sem alteração no repositório.

## Leitura obrigatória

- `AGENTS.md`
- `DESIGN.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`
- `docs/chart-renderer.md`
- contratos do `delfos-api`, quando a tarefa envolver API

## Fluxo obrigatório

1. Identificar se a tarefa pertence à Fase 1.
2. Mapear telas, componentes, rotas, estados e contratos afetados.
3. Verificar se já existe componente compartilhado antes de criar novo.
4. Definir estratégia de responsividade e tema claro/escuro.
5. Confirmar se gráficos passam pelo ChartRenderer.
6. Quebrar a execução em passos pequenos e reversíveis.
7. Definir validações: `flutter analyze`, `flutter test`, build e revisão visual.

## Saída esperada antes de editar

```text
Plano de execução
1. Escopo:
2. Fora de escopo:
3. Documentos consultados:
4. Telas/componentes afetados:
5. Passos:
6. Estados visuais obrigatórios:
7. Riscos e mitigação:
8. Validações finais:
```

## Regras

- Não criar componente visual comum dentro de `features/`.
- Não usar cor hardcoded fora dos tokens.
- Não importar biblioteca de gráfico diretamente em feature.
- Não fazer widget chamar HTTP diretamente.
- Não ignorar mobile/tablet/desktop/wide.
