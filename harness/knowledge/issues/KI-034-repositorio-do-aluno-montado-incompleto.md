# KI-034: repositório próprio do aluno montado incompleto

- **Status:** resolvido (a validar)
- **Aplica-se a:** todos os clientes
- **Fase:** preflight
- **Observado em:** 2026-11
- **Fonte oficial:** não verificado (observação de teste de aluno simulado no VS Code Copilot, chat exportado)

## Assinatura
preflight: repo-proprio ou env-local-ignorado pendente; env.local.yaml aparece em git status

## Causa
O agente copiou arquivos para um repositório novo e deixou de fora .gitignore, .githooks, .specify ou CLAUDE.md; harness/local/ (dados de ambiente) fica sem proteção.

## Diagnóstico (nível A, somente leitura)
git check-ignore -q harness/local/env.local.yaml; git remote -v

## Correção
- **A (sozinho):** —
- **B (com o sim da pessoa):** Rodar ./scripts/new-student-repo.sh <url-do-repositorio-vazio> (a partir de um clone completo do oficial).
- **C (só humano):** —

## Prevenção
Preflight tem os itens repo-proprio e env-local-ignorado; o script recusa clone incompleto.

## Verificação
Preflight sem pendência nesses dois itens.
