# Arquitetura Frontend — Delfos Analytics Web

> Status: documento normativo  
> Stack: Flutter Web + Riverpod + go_router.

---

## 1. Estrutura geral

```text
lib/
├── main.dart
├── bootstrap.dart
├── app.dart
├── core/
│   ├── config/
│   ├── router/
│   ├── theme/
│   ├── network/
│   ├── error/
│   ├── storage/
│   └── i18n/
├── shared/
│   ├── widgets/
│   ├── charts/
│   ├── layout/
│   └── extensions/
└── features/
    ├── auth/
    ├── tenants/
    ├── users/
    ├── permissions/
    ├── connections/
    ├── datasets/
    ├── field_mappings/
    ├── dashboards/
    ├── reports/
    ├── white_label/
    └── preferences/
```

---

## 2. Camadas por feature

Toda feature segue:

```text
features/<feature>/
├── data/
├── domain/
├── application/
└── presentation/
```

### data

- API clients
- DTOs
- mappers
- repositories

### domain

- entidades
- value objects
- regras puras simples

### application

- Riverpod providers
- controllers
- state notifiers
- orchestration

### presentation

- pages
- widgets específicos
- composição visual

---

## 3. Network

Toda chamada HTTP usa `dio` configurado em `lib/core/network/`.

Obrigatório:

- base URL via `--dart-define`
- interceptor de auth
- refresh token quando aplicável
- tratamento padronizado de erro
- request id quando disponível
- timeout

Features não criam cliente HTTP próprio.

---

## 4. Roteamento

Usar `go_router`.

- rotas em `lib/core/router/routes.dart`
- router em `lib/core/router/app_router.dart`
- guards em `lib/core/router/guards.dart`
- nada de `Navigator.push` direto em features

---

## 5. Estado

Usar Riverpod.

Regras:

- estado de tela fica em provider/controller
- widget não faz chamada HTTP direta
- loading/error/empty são modelados explicitamente
- provider deve ser pequeno e testável

---

## 6. Tema

Tokens em `lib/core/theme/tokens.dart`.

- cores semânticas
- espaçamento
- raio
- sombra
- tipografia
- breakpoints

Nenhuma feature usa cor hardcoded.

---

## 7. Design System

Componentes compartilhados em `lib/shared/widgets/`.

Ver `docs/design-system.md` e `docs/widget-catalog.md`.

---

## 8. Gráficos

Usar `lib/shared/charts/chart_renderer.dart`.

Adapters concretos ficam em:

```text
lib/shared/charts/adapters/
```

Features nunca importam libs de gráfico diretamente.

---

## 9. Breakpoints sugeridos

| Nome | Largura |
|---|---|
| mobile | < 640 |
| tablet | 640–1023 |
| desktop | 1024–1439 |
| wide | >= 1440 |

---

## 10. Testes

- providers/controllers com unit test
- widgets compartilhados com widget test
- telas críticas com estados loading/empty/error/permission
- integração para login/dashboard/relatório

---

## 11. Arquivos grandes

- > 300 linhas: avaliar extração
- > 500 linhas: refatorar ou justificar

Quebrar páginas grandes em `presentation/widgets/`.
