# KI-010: log do servidor MCP aparece no repositório

- **Status:** resolvido
- **Aplica-se a:** todos os clientes
- **Fase:** qualquer
- **Observado em:** 2026-11

## Assinatura
`logs/infinity-rules-mcp.log` em `git status`.

## Causa
O servidor MCP grava o log no diretório de trabalho em que é iniciado, que é a raiz do repositório.

## Correção
- **A (sozinho):** conferir que `logs/` está no `.gitignore`.
- **B (com o sim da pessoa):** se já foi versionado, `git rm --cached logs/infinity-rules-mcp.log` e novo commit.

## Prevenção
`logs/` está no `.gitignore`. Nunca usar `git add -A` sem conferir `git status`.

## Verificação
`git status` não lista mais o log.
