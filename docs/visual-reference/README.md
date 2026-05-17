# Referência visual canônica — delfos-web

> Status: **referência visual canônica local.**
> Escopo: fonte visual alvo do produto `delfos-web`.

Esta pasta versiona a base visual do Delfos Analytics — os mockups que
definem a aparência premium alvo do produto. É **referência**, não código de
aplicação.

## Conteúdo

| Arquivo | O que é |
|---|---|
| `delfos-app.html` | Mockup HTML completo do app: shell (sidebar 256/80, topbar 64), 13 telas (visão executiva, conexões, datasets, credenciais, queries, dashboards, relatórios, execuções, de/para, usuários, permissões, auditoria, white label), tema claro e escuro. |
| `delfos-login.html` | Mockup da tela de login (referência futura — auth real é Fase 2, bloqueada). |
| `reference-dashboard.png` | Screenshot de referência do dashboard. |
| `reference-screen.png` | Screenshot de referência adicional. |

## Natureza e uso

- Os mockups são **HTML/CSS/React**, não Flutter. Não são portáveis por cópia
  direta: servem para reinterpretar em widgets Flutter respeitando o Design
  System.
- A camada de **tokens** (cores, spacing, radius, dimensões de shell, tema
  claro/escuro) já foi extraída desta base para
  `lib/core/theme/tokens.dart` — alinhamento confirmado.
- A camada de tokens, o shell e os componentes do Design System já foram
  reinterpretados desta base — alinhamento confirmado na **Baseline Visual
  v1.0 Review (2026-05-16)**. O Baseline Visual é **v1.0** — ver
  [`../layout-base-reference.md`](../layout-base-reference.md).
- O **refinamento premium fino** (micro-interações por token, família mono
  `JetBrains Mono`, granularidade de tokens de borda dark, tela de visão
  executiva) segue como **evolução pós-v1.0** e evolui via tokens.

## O que NÃO fazer com esta pasta

- Não copiar HTML/CSS para dentro de `lib/` — é referência, não fonte.
- Não tratar como decisão de design final de cada tela sem revisão humana.
- Login e white label aqui são referência **futura**; não habilitam auth real
  nem Fase 2.

## Plano de aplicação

A aplicação visual ocorreu nas Fases A-G, concluídas e revisadas pela
Baseline Visual v1.0 Review (2026-05-16). O resumo está em
[`../layout-base-reference.md`](../layout-base-reference.md) §5.2 e o registro
histórico detalhado fase a fase, no [`../../CHANGELOG.md`](../../CHANGELOG.md).
Cada fase foi um PR próprio, com revisão humana — alteração profunda do padrão
visual é stop condition (`delfos-api/docs/agent-stop-conditions.md`).
