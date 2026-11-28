# KI-011: o estado da VPN define se o proxy e o truststore são necessários

- **Status:** resolvido
- **Aplica-se a:** macOS; redes com VPN e Zscaler
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
O login do MCP funcionava e passou a falhar (ou o contrário) sem mudança de configuração. Com a VPN ligada o acesso direto ao ambiente responde 2xx/3xx; com a VPN desligada responde 403 `awselb/2.0`.

## Causa
Com a VPN ligada, o tráfego sai por um caminho aceito pelo balanceador e sem inspeção TLS (certificado de CA pública). Com a VPN desligada, só o proxy local passa, e ele faz inspeção TLS (certificado da empresa). O mesmo cliente precisa de `JAVA_TOOL_OPTIONS` num caso e não no outro.

## Diagnóstico (nível A, somente leitura)
`./scripts/preflight-network.sh`: o acesso direto (2xx/3xx ou 403) e o emissor do certificado mostram em qual estado a rede está.

## Correção
- **A (sozinho):** rodar o script e informar o estado ("VPN ligada: proxy desnecessário" ou "sem VPN: proxy e KeychainStore obrigatórios").
- **B (com o sim da pessoa):** se estiver sem VPN e o processo do cliente não tem as opções, aplicar a correção da KI-004.
- **Recomendação:** manter `JAVA_TOOL_OPTIONS` configurado permanentemente. Com a VPN ligada ele é inofensivo; sem ela, evita a falha.

## Prevenção
O preflight de rede sempre reporta o estado do momento e só trata a ausência das opções como falha quando o acesso direto é bloqueado.

## Verificação
`./scripts/preflight-network.sh` termina sem `[falha]` no estado atual da rede.
