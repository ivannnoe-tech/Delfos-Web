---
name: delfos-web-webapp-testing
description: "Teste visualmente o delfos-web em navegador: Flutter Web, rotas, console, responsividade, tema claro/escuro e jornadas críticas."
---

# Skill — Teste visual e funcional do Flutter Web

Use esta skill quando a tarefa envolver validação de tela renderizada, responsividade real, console do navegador, jornada de usuário, regressão visual ou comportamento em Flutter Web.

## Quando não usar

Não use para testes unitários puros de domínio ou para API backend. Para CI/build, use `delfos-web-ci-fix-review`.

## Leitura obrigatória

- `AGENTS.md`
- `DESIGN.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/chart-renderer.md`

## Objetivo

Validar o que o usuário realmente vê e usa, não apenas o que compila.

## Fluxo obrigatório

1. Garantir que a aplicação esteja rodando em modo adequado para teste.
2. Abrir a rota afetada no navegador ou ferramenta disponível.
3. Verificar erros no console.
4. Testar estados: loading, empty, error, permission e configuração incompleta quando aplicável.
5. Testar tema claro e escuro.
6. Testar breakpoints: mobile, tablet, desktop e wide quando a tela for responsiva.
7. Validar ações principais: clique, filtro, formulário, navegação, modal, tabela, gráfico.
8. Registrar evidências ou limitações quando não for possível executar o teste.

## Checklist visual

- A tela não possui overflow inesperado?
- Topbar/sidebar/filtros mantêm alinhamento?
- Botões têm estados hover/focus/disabled/loading quando aplicável?
- Textos longos não quebram o layout?
- Gráficos possuem legenda/tooltips legíveis?
- Tema claro e escuro preservam contraste?
- Console não mostra erro relevante?

## Comandos úteis quando existirem

```bash
flutter analyze
flutter test
flutter build web
```

## Saída esperada

```text
Teste visual/funcional
- Rota/tela testada:
- Viewports avaliados:
- Tema claro/escuro:
- Ações testadas:
- Console:
- Problemas encontrados:
- Correções aplicadas ou pendentes:
```
