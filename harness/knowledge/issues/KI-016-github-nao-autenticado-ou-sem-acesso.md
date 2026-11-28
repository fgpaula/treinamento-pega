# KI-016: GitHub não autenticado ou sem acesso ao repositório (404)

- **Status:** hipótese (origem: Lab 0; não reproduzido neste harness)
- **Aplica-se a:** todos os clientes
- **Fase:** preflight
- **Observado em:** 2026-11 (relato do Lab 0)

## Assinatura
`gh auth status` indica que não há login; `gh repo view` ou o clone retornam 404 ou "Could not resolve"; o push é recusado.

## Causa
Login do `gh` não feito, conta diferente da convidada, ou convite ao repositório ainda não aceito. Observação: GitHub, Copilot e Pega têm autenticações separadas; cada uma é feita no navegador, pelo fluxo oficial.

## Diagnóstico (nível A, somente leitura)
`gh auth status` e `./scripts/preflight-tools.sh` (item `gh-auth`, que não imprime a conta). Se houver mais de uma conta, conferir qual está ativa.

## Correção
- **A (sozinho):** apontar qual dos casos se aplica.
- **B (com o sim da pessoa):** orientar `gh auth login` (GitHub.com, HTTPS, navegador); aceitar o convite pelo e-mail do GitHub; trocar a conta ativa se for outra.
- **C (só humano):** nunca pedir nem colar tokens ou códigos de autenticação.

## Verificação
`gh auth status` mostra a conta e `gh repo view <dono>/<repositório>` responde.
