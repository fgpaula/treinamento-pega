# KI-001: OAuth falha na troca do código por token (rede corporativa com proxy e inspeção TLS)

- **Status:** resolvido
- **Aplica-se a:** Claude Code, Codex, Copilot; macOS; redes com Zscaler ou proxy equivalente
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
- `Failed to exchange authorization code for tokens` (o navegador conclui o login, mas o MCP falha depois)
- `PKIX path building failed` / `unable to find valid certification path` nos logs do MCP
- `curl` direto ao ambiente devolve HTTP 403 com `server: awselb/2.0`

## Causa
O ambiente Pega fica atrás de um balanceador que só aceita tráfego vindo do proxy corporativo. O navegador usa o proxy pelo PAC do sistema; o Java do MCP **ignora o PAC** e sai direto (403). Quando passa pelo proxy, o proxy faz inspeção TLS com certificado próprio, que o Java não confia (PKIX), porque o truststore do Java não inclui a CA corporativa instalada no Keychain do macOS.

## Diagnóstico (nível A, somente leitura)
1. Proxy do sistema: `scutil --proxy` (procure `ProxyAutoConfigURLString` ou `HTTPSProxy`/`HTTPSPort`).
2. Direto: `curl -sI https://<host-do-ambiente>/` → 403 `awselb/2.0` confirma o bloqueio sem proxy.
3. Pelo proxy: `curl -sI -x http://127.0.0.1:<porta> https://<host-do-ambiente>/` → 3xx/2xx confirma o caminho.
4. Certificado: `echo | openssl s_client -connect <host>:443 -proxy 127.0.0.1:<porta> 2>/dev/null | openssl x509 -noout -issuer` → emissor da empresa (ex.: Zscaler) confirma inspeção TLS.
5. O processo Java recebeu as opções? Ver KI-004.

## Correção
- **A (sozinho):** executar o diagnóstico acima e informar a porta do proxy e o emissor.
- **B (com o sim da pessoa):** configurar o ambiente do **cliente** para que o Java do MCP use o proxy e o Keychain (detalhe por cliente em KI-004):
  `-Dhttps.proxyHost=127.0.0.1 -Dhttps.proxyPort=<porta> -Djavax.net.ssl.trustStoreType=KeychainStore -Djavax.net.ssl.trustStore=NONE`
  Gravar o proxy em `harness/local/env.local.yaml` (`network.https_proxy`), que é pessoal e fica fora do Git. Depois reiniciar o cliente e repetir a chamada.
- **C (só humano):** se a empresa exigir exceção de rede ou outro certificado, abrir pedido à TI.

## Prevenção
O preflight lê `network.https_proxy` e, antes do login, roda os testes 2 e 3 do diagnóstico. Em rede sem proxy, nada disso se aplica; não configurar proxy "por precaução".

## Verificação
`list-available-applications` devolve as aplicações e o login conclui sem erro de troca de token.
