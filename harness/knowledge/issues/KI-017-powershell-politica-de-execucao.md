# KI-017: PowerShell bloqueia a execução de scripts (Windows)

- **Status:** hipótese (origem: Lab 0; não reproduzido neste harness)
- **Aplica-se a:** Windows
- **Fase:** preflight
- **Observado em:** 2026-11 (relato do Lab 0)

## Assinatura
"a execução de scripts foi desabilitada neste sistema" ao rodar um `.ps1`.

## Causa
A política de execução do PowerShell impede scripts não assinados.

## Correção
- **A (sozinho):** explicar o que é e **não** alterar a política por conta própria.
- **B (com o sim da pessoa):** só se a TI autorizar, ajustar a política no escopo do usuário.
- **C (só humano):** pedir à TI. A política é decisão da empresa.

## Observação
O `preflight-tools.sh` é bash; no Windows ele reporta "não aplicável". A versão em PowerShell (`sync-harness.ps1` e correlatos) está pendente na Parte 2.

## Verificação
O script `.ps1` executa sem o erro.
