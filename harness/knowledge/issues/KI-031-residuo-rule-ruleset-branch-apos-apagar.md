# KI-031: registro Rule-RuleSet-Branch permanece depois de apagar a branch pela UI

- **Status:** aceito como resíduo conhecido (não é bloqueio; não apagar pelo agente)
- **Aplica-se a:** Infinity 26; branches criadas pelo intake do ChangeRequest (`pzChangeRequestIntake_Flow`, passo `Create branch`)
- **Fase:** limpeza de teste (depois do authoring)
- **Observado em:** 2026-11-16 (LOCAL001 em 2026-11-14; LOCAL002 apagada pela UI em 2026-11-16)

## Assinatura
- `get-rule` com `RULE-RULESET-BRANCH <ID>` ainda retorna o registro, com `pyBranchID` = `<id em minúsculas>`, depois que a branch foi apagada pela UI.
- `get-rule` com `RULE-RULESET-NAME Core_Branch_<ID>` retorna `pzErrorRuleNotFound` (500).
- `list-available-applications` (contexto da aplicação) não lista o `<ID>` em `pyBranchList`.
- A busca por `<ID>` (todas as aplicações) retorna só o `Rule-RuleSet-Branch` como resultado.

## Fatos verificados
- **LOCAL001:** o registro `RULE-RULESET-BRANCH LOCAL001` existe; o ruleset `Core_Branch_LOCAL001` foi apagado (ver KI-030). Não está na lista de branches da Core.
- **LOCAL002:** o ruleset `Core_Branch_LOCAL002` e a versão `01-01-01` foram apagados pela UI (leitura de 2026-11-16 retornou "not found"). O registro `RULE-RULESET-BRANCH LOCAL002` permanece (`pxUpdateOperator` = operador). Saiu de `pyBranchList` da Core.
- O intake (`pzChangeRequestIntake_Flow`) cria o registro de branch e o anexa à aplicação. Ver `mcp-limitations.md`, seção "Criação de branch (caminho oficial)".

## Não verificado
- Causa de o registro sobreviver à exclusão do ruleset. Não há ferramenta de leitura de histórico nem de exclusão de `Rule-RuleSet-Branch` no MCP.
- Se o registro residual afeta a criação de uma nova branch com o mesmo ID. Não testado (não reutilizar o ID).

## Diagnóstico (nível A)
1. Antes de criar uma branch nova, buscar o ID pretendido (`search`, `allApps` = true). Se o registro `Rule-RuleSet-Branch` existir sem ruleset, é resíduo: escolher outro ID ou registrar a decisão.
2. Confirmar por `get-rule` (`RULE-RULESET-NAME Core_Branch_<ID>`) a ausência do ruleset.

## Correção
- **B (pedir aprovação):** se a pessoa quiser remover o registro residual, faz pela UI. O agente não apaga (sem ferramenta; decisão humana, nível C).
- **A:** não reutilizar o ID de uma branch apagada; usar ID novo para cada história.

## Prevenção
- Usar um ID novo por história, ligado ao ChangeRequest.
- Antes de apagar uma branch pela UI, registrar o ID e o estado no `status.md` da mudança.

## Verificação
- `get-rule` do `Rule-RuleSet-Branch` retorna o registro.
- `get-rule` do `Core_Branch_<ID>` retorna "not found".
- `list-available-applications` não lista o `<ID>` na Core.
