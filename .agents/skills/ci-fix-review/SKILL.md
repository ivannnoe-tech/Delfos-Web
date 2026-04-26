---
name: delfos-web-ci-fix-review
description: Corrija falhas de Flutter analyze/test/build/CI no delfos-web com causa raiz, mudança mínima e validação por comandos.
---

# Skill — Correção de CI, build e testes do delfos-web

Use esta skill quando houver falha em `flutter analyze`, `flutter test`, `flutter build web`, geração de código, GitHub Actions, dependências ou validação pré-commit.

## Quando não usar

Não use para criar funcionalidade nova. Se a correção exigir refatoração grande, use também `delfos-web-execution-plan`.

## Leitura obrigatória

- `AGENTS.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/widget-catalog.md`

## Fluxo obrigatório

1. Ler a mensagem de erro completa antes de editar.
2. Identificar causa raiz.
3. Fazer a menor alteração segura possível.
4. Não desativar análise, testes ou tipagem para “passar”.
5. Rodar novamente o comando que falhou.
6. Se envolver `freezed`/`json_serializable`, validar geração de código.
7. Se não for possível validar, informar claramente o motivo.

## Proibido

- Remover teste que falha sem justificativa.
- Ignorar lint/analyzer com comentário sem motivo documentado.
- Usar `dynamic` para escapar de tipagem sem necessidade.
- Criar hardcode visual para resolver falha de widget test.
- Alterar contrato de API sem revisar impacto no backend.

## Comandos esperados quando existirem

```bash
flutter analyze
flutter test
flutter build web
```

Para geração de código, quando aplicável:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Saída esperada

```text
Correção de CI/build/test
- Erro original:
- Causa raiz:
- Arquivos alterados:
- Correção aplicada:
- Comandos executados:
- Resultado:
- Riscos/pendências:
```
