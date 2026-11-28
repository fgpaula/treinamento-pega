# KI-035: Copilot lê o host do plugin público em ~/.infinity-rules-mcp/config.json

- **Status:** contornado
- **Aplica-se a:** Copilot (VS Code), plugin público infinity-authoring 0.2.2
- **Fase:** preflight
- **Observado em:** 2026-11
- **Fonte oficial:** não verificado (observação de teste de aluno simulado no VS Code Copilot, chat exportado)

## Assinatura
host errado ou ausente no MCP; reinício do cliente necessário para carregar a configuração

## Causa
O plugin público lê a configuração de ~/.infinity-rules-mcp/config.json; mudança só vale após reiniciar o cliente. Plugin experimental (pega-infinity-authoring@Pega) convive e confunde a origem.

## Diagnóstico (nível A, somente leitura)
copilot plugin list; copilot plugin marketplace list; existência (não conteúdo) de ~/.infinity-rules-mcp/config.json

## Correção
- **A (sozinho):** —
- **B (com o sim da pessoa):** Trocar plugin experimental pelo público: copilot plugin uninstall pega-infinity-authoring@Pega; copilot plugin install pegasystems/infinity-ai-plugins:plugins/pega/infinity-ai-plugins/copilot; reiniciar.
- **C (só humano):** —

## Prevenção
pega-preflight passo 0/2c usa o comando do cliente em uso e retoma após reinício (harness/local/setup-state.local.md).

## Verificação
list-skills e list-available-applications respondem após o reinício.
