# WEB-ADR-0001 - Web state management with Riverpod

- **Status**: Accepted
- **Data**: 2026-05-03
- **Repositório**: delfos-web
- **Fase impactada**: Frontend foundation

---

## Contexto

O `delfos-web` precisa consumir catalogos declarativos do `delfos-api`, modelar loading, erro,
vazio, sem permissao e detalhe, e manter providers testaveis por feature. O estado atual ja usa
Riverpod como padrao de arquitetura frontend.

## Decisao

Usar Riverpod como mecanismo principal de estado, providers, controllers e orquestracao de tela.
Widgets nao devem fazer chamadas HTTP diretas; cada feature deve concentrar estado em
application/providers e manter apresentacao separada.

## Alternativas consideradas

- **Bloc** - robusto, mas mais verboso para a foundation atual.
- **Provider puro** - simples, mas menos adequado para composicao e testes de estados assincronos.
- **StatefulWidget local** - aceitavel apenas para estado visual pequeno, nao para dados remotos.

## Consequencias

- Estados ficam previsiveis e testaveis.
- Features podem compor dados entre catalogos sem acoplar UI a client HTTP.
- A equipe precisa manter disciplina para nao criar providers globais grandes demais.

## Fora de escopo

- Reescrever features existentes sem necessidade.
- Introduzir Bloc, Redux ou outro gerenciador paralelo.
- Implementar auth final ou permissao final.
