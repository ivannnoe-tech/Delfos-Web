# DESIGN.md — Delfos Analytics Web

> Status: complemento do Design System canônico.  
> Fonte principal: `delfos-api/DESIGN.md`.

Este arquivo registra regras específicas do Flutter Web. O guia visual principal continua sendo `delfos-api/DESIGN.md`.

---

## 1. Regra principal

Todo visual do `delfos-web` deve usar:

- tokens em `lib/core/theme/tokens.dart`
- temas em `lib/core/theme/`
- componentes em `lib/shared/widgets/`
- layouts em `lib/shared/layout/`
- gráficos via `ChartRenderer`

Nenhuma feature deve criar padrão visual próprio.

---

## 2. Tema claro e escuro

Obrigatório desde o primeiro componente.

- Não usar cor hardcoded.
- Não depender só de opacidade manual.
- Validar contraste.
- Resolver cores pela intenção semântica.
- Testar ambos os temas antes de PR.

---

## 3. Layout

A aplicação deve ter:

- sidebar expansível/recolhível
- topbar consistente
- page header padronizado
- área de conteúdo com grid responsivo
- filtros com altura e alinhamento consistentes
- ações agrupadas por hierarquia

A referência visual do layout (padrão que toda tela deve seguir) está em
`docs/layout-base-reference.md` — referência em consolidação, ainda não 100%
concluída.

---

## 4. Componentes

Componentes compartilhados vivem em `lib/shared/widgets/`.

Features apenas compõem esses componentes.

---

## 5. Gráficos

Features não importam `fl_chart` ou `graphic` diretamente.

Usar apenas `ChartRenderer` e tipos de configuração padronizados.

---

## 6. Estados visuais

Toda tela com dados deve usar componentes padronizados para:

- loading
- vazio
- erro
- sem permissão
- configuração incompleta

---

## 7. Responsividade

Prioridade inicial: desktop web. Ainda assim, não quebrar em tablet/mobile.

Breakpoints e estratégia ficam em `docs/frontend-architecture.md`.
