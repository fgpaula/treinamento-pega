# KI-032: pyBranchID do ChangeRequest diverge das notas de seleção de branch

- **Status:** não resolvida, ambiente antigo (classificação do mantenedor). Não reutilizar o CR.
- **Aplica-se a:** Infinity 26; ChangeRequest PXC-6 (`PEGAACCEL PXC-6`, aplicação Core), criado em 2026-11-16.
- **Fase:** intake do CR, antes e depois do `perform-action` em `pyCaptureChangeRequest`.
- **Observado em:** 2026-11-16 (leituras de `get-application`, `get-assignment` e `get-case-details`).

## Assinatura
- `get-case-details` do CR: `pyBranchID` = `LOCAL003`, e `pyBranchSelectInstructionsForReview` = "Branch Selected: LOCAL002. This branch was selected based on your operator branch preferences."
- `get-assignment` do passo "Capture Change Request", antes do `perform-action`: o campo `.pyBranchID` veio com `LOCAL002`.

## Fatos verificados
- Na criação do CR, `get-application` mostrava `pyBranch` = `LOCAL002` e `pyBranchDevToggle` = true. O CR manteve `LOCAL002` herdado da preferência do momento da criação, mesmo com a preferência limpa depois.
- O `perform-action` em `pyCaptureChangeRequest` foi chamado com `pyBranchID` = `LOCAL003`. Resultado: `status: action performed`, sem erro.
- Leitura posterior: `pyBranchID` = `LOCAL003`. `pyBranchSelectInstructionsForReview` ainda diz `LOCAL002`.
- Fonte: `harness/context/mcp-limitations.md`, seções 7 a 9 (caso PXC-6), e `specs/001-paises-estados-cidades/status.md` (tabela de CRs e observação sobre o PXC-6).

## Não verificado
- Qual dos dois valores vale para a branch do CR. A precedência da preferência (descrita em `AGENTS.md` e em `phase-gates.md`) foi observada na criação (LOCAL002), mas o registro grava LOCAL003. Não verificado o motivo.
- Em qual ruleset de branch as regras do PXC-6 foram gravadas, ou se alguma caiu em `LOCAL002`.

## Diagnóstico (nível A)
1. Ler `get-case-details` do CR e comparar `pyBranchID` com a branch que a pessoa pretende usar.
2. Ler `pyBranchSelectInstructionsForReview`. Se mencionar outra branch, registrar a divergência e parar (passo 5 de `pega-changerequest-branch`).

## Correção
- **B (pede "sim" da pessoa):** não reutilizar o CR. Decidir com o mantenedor se o CR fica aberto ou se a história segue em outro CR. Não há ferramenta para cancelar CR; a limpeza é pela UI.
- **A:** nenhuma correção automática.

## Prevenção
- Antes do `create-case` de CR, a preferência de branch deve estar limpa (`pega-changerequest-branch`, passo 1).
- Depois do `create-case`, comparar `pyBranchID` e `pyBranchSelectInstructionsForReview` antes de qualquer `perform-action`.

## Verificação
- `get-case-details` mostra o mesmo ID em `pyBranchID` e em `pyBranchSelectInstructionsForReview`.
