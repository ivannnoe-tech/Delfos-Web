---
name: delfos-web-design-system-review
description: Use para criar ou revisar componentes visuais, tokens, tema claro/escuro, botões, cards, inputs, modais, tabelas, toolbar, sidebar, layout e consistência visual.
---

# Skill — Revisão do Design System Delfos Web

Use esta skill quando a tarefa envolver UI, componentes compartilhados, tokens, tema, layout, botões, cards, formulários, tabelas, toolbar, sidebar, responsividade visual ou white label.

## Leitura obrigatória antes de agir

- `AGENTS.md`
- `DESIGN.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`
- `docs/frontend-architecture.md`

## Objetivo

Garantir uma interface consistente, reutilizável, responsiva, acessível e pronta para tema claro/escuro e white label.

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
