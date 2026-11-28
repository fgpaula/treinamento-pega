# KI-005: escrita de regra recusada por falta do ChangeRequest

- **Status:** resolvido
- **Aplica-se a:** Pega MCP (`create-rule`, `update-rule`, `copy-rule`)
- **Fase:** authoring
- **Observado em:** 2026-11

## Assinatura
`changeRequestID is required`

## Causa
As ferramentas de escrita de regra exigem o `changeRequestID` no schema. Sem ele, a chamada falha. Isso é o comportamento esperado e protege o ruleset base.

## Diagnóstico (nível A)
Conferir se existe um ChangeRequest em `Open-Authoring` para a mudança e se o ID foi passado à chamada.

## Correção
- **A (sozinho):** se o plano de authoring foi aprovado e o ChangeRequest existe, passar o `changeRequestID` correto. Para alterar uma regra que ainda não está na branch, usar `copy-rule` antes de `update-rule`.
- **B (com o sim da pessoa):** se não há ChangeRequest, criar um (`create-case`, tipo `PegaAccel-GenAI-ChangeRequest`) somente depois do plano aprovado, com `pyBranchID` válido (ver KI-006).
- **C (só humano):** nunca contornar escrevendo no ruleset base.

## Observação
`create-case`, `perform-action` e `trigger-optional-process` **não** exigem ChangeRequest no schema. Não alteram regra, mas gravam estado de caso; tratar como escrita.

## Prevenção
Um ChangeRequest por sessão, criado após o plano aprovado (skill `methodology-change-request-workflow` do runtime).

## Verificação
A escrita seguinte retorna sucesso e a regra aparece na branch do ChangeRequest.

## Premissa histórica (plugin 0.0.x) e relato sobre o plugin 0.2.2
- **Verificado no plugin 0.0.x (2026-11):** o erro `changeRequestID is required` e a skill `methodology-change-request-workflow` existiam nesse plugin. Esta KI descreve esse comportamento.
- **Verificado em 2026-11-16 (sessão com o plugin infinity-authoring 0.2.2, perfil isolado; ver mcp-limitations.md, seção "Plugin público 0.2.2"):** no plugin 0.2.2, o schema de `create-rule`, `update-rule` e `copy-rule` exige `branchID` e `changeDescription`, sem `changeRequestID`, e a skill `methodology-change-request-workflow` não existe no catálogo.
- **Não verificado:** se o servidor valida a existência da branch informada.
- **Decisão D1 (2026-11-16):** o ChangeRequest continua obrigatório no harness. O `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring.
- Os diagnósticos A, B e C acima continuam válidos como registro do 0.0.x. Não foram testados no 0.2.2.
