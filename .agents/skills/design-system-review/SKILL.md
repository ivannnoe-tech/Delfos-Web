---
name: delfos-web-design-system-review
description: "Revise Design System Flutter: tokens, tema claro/escuro, botões, cards, inputs, modais, tabelas, toolbar, sidebar e layout."
---

# Skill — Revisão do Design System Delfos Web

Use esta skill quando a tarefa envolver UI, componentes compartilhados, tokens, tema, layout, botões, cards, formulários, tabelas, toolbar, sidebar, responsividade visual ou white label.

## Quando não usar

Não use para regra de negócio, chamada HTTP ou ChartRenderer específico. Para gráficos, use `delfos-web-chart-renderer-review`.

## Leitura obrigatória antes de agir

- `AGENTS.md`
- `DESIGN.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`
- `docs/frontend-architecture.md`

## Objetivo

Garantir uma interface consistente, reutilizável, responsiva, acessível e pronta para tema claro/escuro e white label.

## Fluxo obrigatório

1. Verificar se já existe componente compartilhado equivalente.
2. Definir tokens necessários antes de criar estilos locais.
3. Validar tema claro e escuro.
4. Validar responsividade mínima.
5. Garantir estados loading, empty, error, permission e configuração incompleta quando aplicável.
6. Evitar componente específico demais dentro de feature.

## Regras obrigatórias

- Nenhuma cor hardcoded em feature.
- Nenhum botão/card/input/modal/tabela comum criado dentro de feature.
- Componentes compartilhados nascem em `lib/shared/widgets/`.
- Layouts compartilhados nascem em `lib/shared/layout/`.
- Tokens ficam em `lib/core/theme/`.
- Tema claro e escuro são obrigatórios desde o início.
- White label deve trocar tokens, não reescrever componentes.
- Ícone não substitui texto em ação crítica.
- Loading deve impedir duplo clique em ações assíncronas.
- Ação destrutiva deve ser visualmente distinta.

## Componentes iniciais esperados

- `DelfosButton`
- `DelfosIconButton`
- `DelfosCard`
- `DelfosInput`
- `DelfosSelect`
- `DelfosTable`
- `DelfosModal`
- `DelfosToolbar`
- `DelfosFilterBar`
- `DelfosAppShell`
- `DelfosSidebar`
- `DelfosTopbar`
- `DelfosPageScaffold`

## Checklist visual

- Existe hierarquia clara de título, conteúdo e ação?
- Espaçamento está consistente?
- A tela funciona em claro e escuro?
- A tela funciona nos breakpoints definidos?
- A ação principal é clara?
- Estados loading/empty/error/permission existem?
- O componente pode ser reutilizado?
- O design respeita `DESIGN.md`?

## Saída esperada

- componentes criados/alterados;
- tokens utilizados/adicionados;
- evidência de tema claro/escuro;
- observações de responsividade;
- pendências visuais.
