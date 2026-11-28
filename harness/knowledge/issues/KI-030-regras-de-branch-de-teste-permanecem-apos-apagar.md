# KI-030: regras de uma branch de teste permanecem no servidor depois de apagar a branch

- **Status:** aberto (limpeza incompleta; causa e procedimento suportado não verificados)
- **Aplica-se a:** Infinity 26; branches de authoring com data objects (Data Designer, Local data storage)
- **Fase:** limpeza de teste (depois do authoring)
- **Observado em:** 2026-11

## Assinatura
- Depois de apagar a branch de teste, a busca por nome não encontra mais as classes, data objects e data pages do trabalho, mas ainda encontra as classes History- criadas junto com elas (`History-BRC-Core-Data-*`).
- `search-rules` e `get-rule` com o nome da classe de trabalho retornam "not found", enquanto `get-rule` da History- correspondente ainda retorna a regra.
- Observação: a versão inicial desta entrada (pedida no registro) dizia que classes e data objects continuariam visíveis. A leitura verificada mostrou o contrário; a assinatura acima segue a leitura verificada.

## Fatos verificados
- Com a branch `LOCAL001` ativa, a leitura das regras retornou `ruleSet` = `Core_Branch_LOCAL001`, versão `01-01-01`, e as classes, ClassMetadata, data objects, data pages, propriedades e associations do trabalho estavam no servidor.
- Depois da primeira exclusão, a leitura seguinte não encontrou mais: classes `BRC-Core-Data-*` do trabalho, seus ClassMetadata, Rule-DataObject, data pages `D_*` e `D_*List`, propriedades e associations. `History-BRC-Core-Data-Pais` e `History-BRC-Core-Data-Estado` continuaram existindo, com `ruleSet` = `Core_Branch_LOCAL001`, `pxUpdateOperator` = operador do trabalho, `pyInitialVersion` = `01-01-01`, `pyCreateDedicatedTable` = `true`.
- Na leitura de nova verificação (posterior à segunda exclusão), `History-BRC-Core-Data-Pais` e `History-BRC-Core-Data-Estado` não existem mais (`get-rule` retorna "Rule not found").
- Na mesma leitura, a busca por `Pais`, `Estado` e `PaisN` não encontrou nenhuma regra. A busca por `BRC-Core-Data` retornou apenas `-Account`, `-Card`, `-CreditProfile`, `-Customer` e as History- delas, que já existiam antes do trabalho (timestamps de 2026-09-14).
- O ChangeRequest `PXC-4` continua existindo, com `pyStatusWork` = `Open-Authoring`, `pyBranchID` = `LOCAL001` e `pxUpdateDateTime` = 2026-11-13 19:29:01 UTC, sem alteração nos campos lidos.

## Fatos informados pelo usuário (confirmados pela leitura, causa não verificada)
- A branch foi removida pela ferramenta de exclusão de ruleset do Dev Studio (Delete a RuleSet).
- A ferramenta precisou ser executada **duas vezes**: a primeira deixou duas classes History- (`History-BRC-Core-Data-Pais` e `History-BRC-Core-Data-Estado`); a segunda as removeu.
- A leitura confirma o resultado final (as duas History- não existem mais). Não tenho acesso à sequência de telas nem ao motivo de a primeira execução não ter removido tudo.

## Não verificado
- Causa de a primeira execução ter deixado as History- e a segunda tê-las removido. Não há causa confirmada.
- Estado das tabelas dedicadas `pr_*` (existência e conteúdo).
- Estado dos registros de dados.
- O que acontece com o caso (ChangeRequest) quando a branch é apagada: a leitura mostra que o caso permanece com a branch `LOCAL001`, mas não sei o efeito da exclusão sobre ele nem se a exclusão é refletida nele.
- Se alguma regra de `Core` (qualquer versão) foi alterada no mesmo dia. A busca não filtra por ruleset nem por data, e não há como listar as regras de um ruleset com as ferramentas usadas (a busca por `Core_Branch_LOCAL001` não retorna nada).
- Se a branch `LOCAL001` ainda existe no servidor. Nenhuma ferramenta usada lista branches.

## Diagnóstico (nível A)
1. Liste as regras da branch antes de apagar: busca por cada prefixo do trabalho (`BRC-Core-Data`, `D_`, nome do objeto), com `allApps` = true.
2. Para cada History- criada, confirme o `ruleSet` com `get-rule` (`detail` = full).
3. Depois de apagar, repita a busca pelos mesmos nomes. Se algum item aparecer, a limpeza está incompleta.

## Correção
- **B (pedir aprovação):** se restar regra da branch depois da exclusão, a remoção precisa ser feita pela pessoa no App Studio ou no Dev Studio. O MCP não apaga regras (não há `delete-rule`).
- **B:** a remoção de tabelas `pr_*` e de registros é decisão do DBA ou de quem administra o banco. Não executar DELETE ou DROP por conta própria.

## Prevenção
- Antes de apagar a branch, listar as regras dela e o ruleset de cada History- (passos 1 e 2 acima). Guardar a lista no `status.md` do ID.
- Depois de apagar, verificar pela busca que nada sobrou (passo 3). Registrar o resultado.
- Não reaproveitar nomes de classe de teste antes de confirmar que as regras antigas e as tabelas `pr_*` foram tratadas. Ver a pergunta sobre o comportamento de recriação em `harness/context/mcp-authoring-limits.md`.

## Verificação
- Busca pelos nomes do trabalho retorna zero itens (exceto History- confirmadas como resíduo).
- `get-rule` de cada item de resíduo confirma o ruleSet.
- Situação das tabelas `pr_*`: confirmada por quem administra o banco; até lá, marcar como não verificada.
