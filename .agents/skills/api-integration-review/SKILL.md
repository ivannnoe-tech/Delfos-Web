---
name: delfos-web-api-integration-review
description: "Revise integração HTTP Flutter com delfos-api: dio, clients, DTOs, repositories, mappers, auth, erros, loading e contratos."
---

# Skill — Integração do delfos-web com delfos-api

Use esta skill quando a tarefa envolver chamadas HTTP, `dio`, clients, repositories, DTOs, mappers, autenticação, tratamento de erro, loading, retry, refresh token ou consumo de contratos do `delfos-api`.

## Quando não usar

Não use para UI sem API, ChartRenderer sem backend ou regra visual. Para mudança de contrato no backend, acione também `delfos-api-contract-review` no repositório da API.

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

## Fluxo obrigatório

1. Ler o contrato da API antes de criar DTO.
2. Criar client/repository na camada `data`.
3. Separar DTO de entidade de domínio.
4. Criar mapper explícito.
5. Modelar estados de loading, empty, error, permission e configuração incompleta.
6. Mapear erro HTTP para erro de aplicação.
7. Garantir que widget não conhece `dio`, URL ou payload bruto.

## Regras obrigatórias

- Widget não chama HTTP.
- Provider/controller não monta URL por concatenação insegura.
- Client HTTP usa configuração de `core/network`.
- DTO é separado da entidade de domínio.
- Mapper converte DTO para domínio.
- Erro da API vira erro padronizado de aplicação.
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

## Saída esperada

- clients/repositories/mappers criados/alterados;
- contratos consumidos;
- estados de tela cobertos;
- erros modelados;
- testes/validações executados ou pendentes.
