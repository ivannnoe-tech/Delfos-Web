# Changelog — delfos-web

Todas as mudanças relevantes deste repositório devem ser registradas aqui.

O formato segue a ideia do Keep a Changelog e usa versionamento semântico quando o projeto passar a ter releases formais.

## [Unreleased]

### Added

- Documentação inicial de governança do repositório.
- Skills de repositório para orientar agentes de IA/Codex.
- Templates de issue e pull request.
- `docs/layout-base-reference.md`: layout base documentado como referência
  visual do produto em consolidação (não 100% concluído), com a camada de
  governança agent-ready definindo que telas novas/alteradas seguem o layout
  base e que telas freestyle exigem validação humana.

### Changed

- N/A

### Fixed

- N/A

### Security

- N/A

## [0.1.0] - 2026-05-15

> Marco inicial honesto da foundation Flutter Web. Entradas anteriores a este
> marco não foram rastreadas em detalhe; a partir daqui o changelog passa a
> registrar entregas relevantes.

### Added

- `api_status`: healthcheck da API via `/health`.
- `data_catalog`: telas de catálogo para datasets, query-definitions e dashboard-definitions, com listagem, busca, filtro e paineis de detalhe declarativos.
- `report_definitions`: tela de catálogo de report-definitions.
- Builders declarativos para query, dashboard e report (composição declarativa, sem execução real).
- `runtime`: Runtime Monitor Foundation com requisições de execução, dry-run e demo-execute (execução de conector real permanece proibida).
- `connections`, `credentials`, `field_mappings`: telas de catálogo para conexões, credenciais e mapeamentos De-Para.
- Design System inicial em `lib/shared/widgets/` (botão, card, badge e estados de tela) e componentes de catálogo.

## Como manter

Use `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed` e `Security`. Não registre secrets, nomes de clientes sem autorização ou payloads reais.
