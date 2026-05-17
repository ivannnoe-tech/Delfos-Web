# Acessibilidade — delfos-web

Padrão mínimo de acessibilidade para telas, formulários, gráficos e dashboards.

## Regras gerais

- Texto deve ter contraste suficiente nos temas claro e escuro.
- Elementos interativos devem ter área de clique adequada.
- Navegação por teclado deve ser considerada.
- Estados de foco devem ser visíveis.
- Ícones importantes devem ter rótulo textual ou tooltip acessível.
- Cores não podem ser o único meio de comunicar informação.

## Formulários

- Todo campo deve ter label clara.
- Campos obrigatórios devem ser indicados.
- Erros devem informar como corrigir.
- Confirmações destrutivas devem ser explícitas.

## Tabelas, relatórios e gráficos

- Gráficos devem ter título, contexto e unidade.
- Tooltips complementam, não substituem informação essencial.
- Estados vazios devem explicar o motivo e o próximo passo.

## Overlays (modal, drawer, toast)

- O título de modal e drawer é cabeçalho acessível (`Semantics(header: true)`).
- O botão de fechar de modal/drawer/toast é um botão nomeado
  (`IconButton` com `tooltip: 'Fechar'`).
- Toast é live region (`Semantics(liveRegion: true)`) — feedback transitório
  é anunciado sem roubar foco.
- Elementos decorativos de overlay (ex.: faixa de acento do toast) ficam fora
  da árvore de semântica (`ExcludeSemantics`) para não virar ruído.

## Jornada mínima coberta (Fase G.1)

Shell/topbar → tela de catálogo (Queries) → busca/filtro → abrir builder
modal → fechar → toast de erro/sucesso. Foco visível em componentes
interativos existentes; rótulos/tooltip/`semanticLabel` em ações importantes;
overlays não invisíveis para leitor de tela. Sem refatoração ampla de a11y.

## Checklist

- [ ] Funciona em tema claro e escuro.
- [ ] Contraste adequado.
- [ ] Não depende apenas de cor.
- [ ] Formulários têm labels e erros.
- [ ] Gráficos possuem título/contexto/unidade.
- [ ] Overlays: título como cabeçalho, fechar nomeado, toast como live region.
