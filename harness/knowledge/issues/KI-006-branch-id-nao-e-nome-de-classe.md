# KI-006: ID da branch não é nome de classe nem tipo de caso

- **Status:** resolvido
- **Aplica-se a:** authoring (ChangeRequest)
- **Fase:** intake e authoring
- **Observado em:** 2026-11

## Assinatura
- A branch foi nomeada com o nome de uma classe, ou com `PegaAccel-GenAI-ChangeRequest`
- O servidor rejeita o `pyBranchID`
- ID começa com `px`, `py` ou `pz`, ou tem menos de 3 ou mais de 16 caracteres

## Causa
`PegaAccel-GenAI-ChangeRequest` é o **tipo de caso** do ChangeRequest, não uma branch. O ID da branch (`pyBranchID`) é informado no intake, a partir da história.

## Regras (fonte: skill de runtime `methodology-change-request-workflow`)
- 3 a 16 caracteres; **não** pode começar com `px`, `py` ou `pz` (sem diferenciar maiúsculas).
- Branch, ruleset e versão usam **exatamente o mesmo valor**, sem sufixos como `br` ou `branch`, sem abreviar nem reescrever.
- O ID vem da história (ex.: chave do work item), nunca do nome da classe.

## Diagnóstico (nível A)
Comparar o valor com as regras acima antes de criar o caso.

## Correção
- **A (sozinho):** derivar um ID válido da história e mostrá-lo.
- **B (com o sim da pessoa):** confirmar o ID antes de `create-case`.

## Verificação
O ChangeRequest é criado e as regras caem na branch com o mesmo nome.
