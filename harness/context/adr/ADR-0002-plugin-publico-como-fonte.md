# ADR-0002: plugin público como fonte do MCP de autoria Pega

- **Data:** 2026-11-16
- **Status:** aceita (decisão do mantenedor)

## Decisão

Para MCP de autoria Pega, usar sempre o plugin público (repositório `pegasystems/infinity-ai-plugins`, plugin `infinity-authoring`). A instalação atual, de canal experimental interno da Pega (acesso por SSO), não é adotada. Para as demais referências, preferir fontes públicas, exceto o que já existe no repositório. Versão: sempre a pública mais recente; versões 0.0.x são só histórico.

## Motivo

- O canal interno exige acesso por SSO (registrado em `harness/context/plano-plugin-publico.md`, seção 1).
- Versões 0.0.x são de canal interno; o texto as restringe a histórico e a segurança/compliance.

## Fonte

- `AGENTS.md`, linha "Origem do MCP de autoria Pega" e linha "Versão do plugin".
- `harness/context/plano-plugin-publico.md`, primeira linha ("Decisão do mantenedor (2026-11-16)").
- `harness/integrations/registry.yaml` (`latest_public_verified`: 0.2.2, 2026-11-16).
