# KI-004: como cada cliente repassa o ambiente de rede ao servidor MCP

- **Status:** resolvido (Copilot com ressalva)
- **Aplica-se a:** Claude Code, Codex, Copilot; macOS
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
Depois de definir o proxy e o truststore, o KI-001 persiste. No processo Java do MCP não aparece `JAVA_TOOL_OPTIONS`.

## Causa
O servidor MCP é um processo filho do cliente. Cada cliente decide quais variáveis ele herda. Além disso, **vários clientes podem manter processos MCP ao mesmo tempo**; ao verificar, é preciso olhar o processo do cliente em questão e não o primeiro da lista.

## Diagnóstico (nível A, somente leitura)
1. Listar os processos: `pgrep -fl infinity-rules-mcp.jar`.
2. Para cada PID, ver a variável: `ps eww -p <PID> | tr ' ' '\n' | grep JAVA_TOOL_OPTIONS`. O `tr` quebra o valor no primeiro espaço; para o valor completo: `ps eww -p <PID> | grep -o "JAVA_TOOL_OPTIONS=.*NONE"`.
3. Descobrir o cliente dono: `ps -o pid,ppid,command -p <PID> $(ps -o ppid= -p <PID>)` (o pai mostra Claude, Codex ou VS Code).

## Correção (nível B, com o sim da pessoa)
Valor a repassar: `-Dhttps.proxyHost=127.0.0.1 -Dhttps.proxyPort=<porta> -Djavax.net.ssl.trustStoreType=KeychainStore -Djavax.net.ssl.trustStore=NONE`

| Cliente | Onde |
|---|---|
| Claude Code | `~/.claude/settings.json`, chave `env.JAVA_TOOL_OPTIONS`; reiniciar o Claude Code por completo |
| Codex | O Codex não repassa a variável ao servidor do plugin. Registrar um alias local que reutiliza o script do plugin: `codex mcp add pega-infinity-authoring-local --env PEGA_BASE_URL=<url> --env 'JAVA_TOOL_OPTIONS=<valor>' -- bash <caminho>/codex-runtime/bin/start-server.sh`; abrir sessão nova e usar o servidor `-local` |
| Copilot | `env.JAVA_TOOL_OPTIONS` no `.mcp.json` do plugin instalado. **Frágil:** atualizar o plugin sobrescreve; preferir um alias local (`copilot mcp add --env …`) |
| Claude Desktop (sessões embutidas, caminho `Application Support/Claude/claude-code/…`) | **Observado:** os processos MCP dessas sessões não tinham `JAVA_TOOL_OPTIONS` mesmo com o `settings.json` configurado. Não configurado ainda; fora do escopo dos clientes principais (Copilot, Claude Code no VS Code, Codex). O `preflight-network.sh` os lista como "Claude Desktop" |

## Prevenção
`./scripts/mcp-config.sh plan all` mostra, sem alterar nada, o que a configuração de cada cliente precisaria (a partir de `harness/local/env.local.yaml`); `apply <cliente> --yes` aplica depois do "sim" da pessoa (Claude Code: `settings.json` com backup; Codex: alias local; Copilot: só orientação, ainda não validado). O preflight confere o processo do cliente em uso.

## Verificação
O `ps eww` do processo do cliente mostra a variável e `list-available-applications` funciona.
