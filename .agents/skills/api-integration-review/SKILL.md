---
name: delfos-web-api-integration-review
description: Use para criar ou revisar clients HTTP com dio, DTOs, repositories, mappers, autenticação, tratamento de erro e consumo de contratos do delfos-api pelo Flutter Web.
---

# Skill — Integração do delfos-web com delfos-api

Use esta skill quando a tarefa envolver chamadas HTTP, `dio`, clients, repositories, DTOs, mappers, autenticação, tratamento de erro, loading, retry, refresh token ou consumo de contratos do `delfos-api`.

## Leitura obrigatória antes de agir

- `AGENTS.md`
- `docs/frontend-architecture.md`
- `docs/design-system.md`
- `docs/chart-renderer.md`
- contratos do `delfos-api` quando disponíveis

## Objetivo

Garantir que o frontend consuma a API por camadas claras, sem acoplar widgets a HTTP, payload bruto ou detalhes internos do backend.

## Estrutura esperada por feature

```text
features/<feature>/
├── data/
│   ├── clients/
│   ├── dto/
│   ├── mappers/
│   └── repositories/
├── domain/
├── application/
└── presentation/
```

## Regras obrigatórias

- Widget não chama HTTP.
- Provider/controller não monta URL por concatenação insegura.
- Client HTTP usa configuração de `core/network`.
- DTO é separado da entidade de domínio.
- Mapper converte DTO para domínio.
- Erro da API vira erro padronizado de aplicação.
- Loading, empty, error, permission e configuração incompleta são modelados.
- Token fica em storage seguro definido pelo projeto.
- Base URL vem de configuração, não de hardcode.

## Tratamento de erro esperado

Diferenciar:

- erro de validação
- não autenticado
- sem permissão
- timeout
- API indisponível
- contrato inesperado
- erro desconhecido

## Checklist

- A feature não usa `dio` diretamente em widget?
- Há DTOs e mappers?
- Estados de tela estão modelados?
- Erros são apresentados de forma segura?
- O contrato do backend foi respeitado?
- Testes cobrem sucesso e erro?
- Não há endpoint/base URL hardcoded?
