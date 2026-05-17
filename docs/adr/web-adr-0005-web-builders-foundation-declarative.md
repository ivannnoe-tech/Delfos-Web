# WEB-ADR-0005 - Declarative builders foundation

- **Status**: Accepted
- **Data**: 2026-05-03
- **Repositório**: delfos-web
- **Fase impactada**: Frontend foundation e fases futuras de produto

---

## Contexto

O `delfos-web` ja possui builders foundation para Query, Dashboard, Widget e Report. Eles ajudam a
editar contratos declarativos do `delfos-api`, mas nao executam dados reais e nao representam o
builder premium final.

## Decisao

Manter Query Builder, Dashboard Builder, Widget Builder e Report Builder como foundation
declarativos. Eles devem editar apenas campos permitidos pelos contratos atuais, sanitizar JSON
livre, respeitar roles temporarias e deixar runtime real para fases futuras.

## Alternativas consideradas

- **Drag-and-drop premium agora** - rejeitado porque aumentaria escopo sem runtime real.
- **Runtime real no builder** - rejeitado porque conector, worker, fila e cache nao existem.
- **Remover builders ate a fase premium** - rejeitado porque a foundation precisa validar fluxo
  declarativo ponta a ponta.

## Consequencias

- O produto consegue demonstrar o ciclo declarativo de catalogos.
- A UI evita prometer execucao real enquanto a API entrega apenas foundation.
- Evolucao premium futura devera separar experiencia visual de runtime real aprovado.

## Fora de escopo

- Drag-and-drop avancado.
- Query builder SQL real.
- Execucao real de query, dashboard ou report.
- Conector real, worker, fila, cache, scheduler ou local agent.
- Export real de PDF, Excel ou CSV.
