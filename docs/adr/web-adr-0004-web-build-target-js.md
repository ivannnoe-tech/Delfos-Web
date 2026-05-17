# WEB-ADR-0004 - Flutter Web JS as supported build target

- **Status**: Accepted
- **Data**: 2026-05-03
- **Repositório**: delfos-web
- **Fase impactada**: Build e operacao frontend

---

## Contexto

O alvo operacional documentado do `delfos-web` e Flutter Web JS. Wasm permanece experimental no
projeto enquanto houver incompatibilidade operacional com `flutter_secure_storage_web`.

## Decisao

Suportar oficialmente o build Flutter Web JS (`flutter build web`) nesta fase. Wasm fica deferido
ate haver compatibilidade, necessidade clara e validacao de dependencias.

## Alternativas consideradas

- **Habilitar Wasm agora** - rejeitado por risco de incompatibilidade com dependencia web atual.
- **Manter multiplos alvos web oficiais** - rejeitado para reduzir variacao de build nesta fase.
- **Migrar para frontend nao Flutter** - fora do escopo e contrario ao stack atual.

## Consequencias

- CI e validacao local podem focar em Flutter Web estavel.
- Wasm pode ser reavaliado quando a stack de dependencias permitir.
- O produto evita prometer um alvo que ainda nao esta validado.

## Fora de escopo

- Remover `flutter_secure_storage_web`.
- Implementar build Wasm oficial.
- Alterar stack Flutter Web.
