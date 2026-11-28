# KI-007: skills do Spec Kit não aparecem ou os scripts falham (raiz errada)

- **Status:** resolvido
- **Aplica-se a:** Copilot (VS Code), Claude Code, Codex
- **Fase:** spec
- **Observado em:** 2026-11

## Assinatura
Os comandos `speckit-*` não são listados; scripts de `.specify/` falham com caminho não encontrado.

## Causa
As skills e os scripts resolvem caminhos a partir da raiz do repositório (onde estão `.git`, `.specify/` e `.github/skills/`). Abrir uma pasta pai ou uma subpasta quebra a descoberta.

## Diagnóstico (nível A)
`git rev-parse --show-toplevel` e comparar com a pasta aberta no editor.

## Correção
- **A (sozinho):** avisar qual é a raiz correta.
- **B (com o sim da pessoa):** abrir a raiz do repositório (`code <raiz>`); em multi-root, a raiz do harness deve ser uma das pastas.

## Verificação
Os comandos `speckit-*` aparecem e o primeiro script roda.
