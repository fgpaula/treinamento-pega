# KI-038: copy-rule falha em propriedade com regra When ("myStepPage is null") e ruleset de branch "not candidate" em cópias simultâneas

- **Status:** aberto
- **Aplica-se a:** Pega Infinity (GestaoEv 01.01.01, ambiente findes-sdd); ferramenta `copy-rule` do MCP de authoring
- **Fase:** authoring
- **Observado em:** 2026-11-28 (run da US-16027, CR PXC-5, branch US-16027)
- **Fonte oficial:** não verificada; o catálogo do runtime tem a skill `authoring-branch-ruleset-not-candidate` (citada em `runtime-skills.md`, ligada a `Rule-Test-Unit-Case`), cujo conteúdo não foi lido neste caso

## Assinatura

- `copy-rule` de `Rule-Obj-Property` devolve 500 com: `Rule creation failed Create new record failed: in in RULE-OBJ-WHEN @BASECLASS: Cannot invoke "...ClipboardPage.hasMessages()" because "myStepPage" is null`. Repetiu em sequência, uma regra por vez, nos campos Email, Cargo, Código de confirmação, Confirmação enviada e CPF (sem relação com concorrência).
- Com 19 `copy-rule` disparados no mesmo segundo, 12 devolveram `Create new record failed: Branch ruleset not candidate`, 7 copiaram e 1 falhou com o erro de When acima. Em sequência, o "not candidate" não reapareceu.
- `copy-rule` de `Rule-Obj-Class` é recusado: "rule type 'RULE-OBJ-CLASS' is not supported by copy-rule".

## Causa

Não verificada. Hipóteses: (1) o erro de When ocorre ao copiar propriedades que têm regra When associada (obrigatoriedade ou validação); (2) o "not candidate" é uma corrida na primeira escrita do ruleset de branch quando há chamadas simultâneas. Nenhuma das duas foi confirmada.

## Diagnóstico (nível A, somente leitura)

- Ler com `get-rule` full a propriedade que falhou e anotar o que a diferencia das que copiaram (When, validação, tipo, referência).
- Conferir com `list-rules` quais regras existem de fato em `<APP>_Branch_<ID>` depois do erro; nunca presumir que a cópia falhou sem cancelar nada.

## Correção

- **A (sozinho):** parar a cadeia no primeiro erro de escrita, trazer o texto exato e relatar o estado da branch. Não repetir nem seguir para o próximo item.
- **B (com o sim da pessoa):** tentar outra via de escrita para a regra (por exemplo `create-rule` ou `update-rule`), uma por vez.
- **C (só humano):** descartar o CR e a branch parcial na UI do Pega.

## Prevenção

- Escritas no Pega são sequenciais e a primeira roda sozinha (`pega-changerequest-authoring`, passo 3a).
- Regra igual ao confirmado não é copiada (`phase-gates.md`, gate de existência, 3a).

## Verificação

Não resolvido: a causa do erro de When segue aberta.
