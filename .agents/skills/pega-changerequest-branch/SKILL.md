---
name: pega-changerequest-branch
description: >-
  Cria o ChangeRequest e a branch de authoring na ordem verificada (preferência limpa antes do create-case, intake com pyBranchID, ruleset da branch ausente até a primeira escrita, depois a pessoa liga a preferência na UI). Use antes de qualquer data object ou referência, ou quando a história pedir um CR.
---

# pega-changerequest-branch

**Fase:** authoring, antes de qualquer escrita de regra.
**Entrada:** ID da branch (3 a 16 caracteres, sem começar com `px`, `py` ou `pz`), aplicação-alvo, rótulo do CR, descrição, lista de pendências (pyToDos) derivada do pedido.
**Saída:** CR em Open-Authoring com o `pyBranchID` certo, branch anexada à aplicação, e a preferência de branch confirmada pela pessoa.

## Pré-requisitos

1. **Gate de escolha de branch** (`harness/gates/phase-gates.md`, seção "Gate de escolha de branch"): branch nova ou reutilizar, com a resposta registrada na spec e no `status.md`. Sem resposta, não avance.
2. **Aplicação da spec escolhida no preflight:** `switch-application-context` para ela e `get-application`. Voltar ao contexto original ao fim.
3. **ID da branch**: não reaproveitar resíduo. Resíduo = registro `Rule-RuleSet-Branch` sem ruleset (KI-031, `harness/knowledge/issues/KI-031-residuo-rule-ruleset-branch-apos-apagar.md`).
4. **Conferência dos nomes da receita (primeiro uso em cada ambiente).** Confirmar por leitura que existem o case type `PegaAccel-GenAI-ChangeRequest`, a ação `pyCaptureChangeRequest` e os nomes `Pega-Authoring-DataObject` e `pzCollectRuleDefaults` que a receita de data object usa, **`list-casetypes` não serve para esta conferência:** ele lista só os case types da aplicação em uso (ex.: GestaoEv mostra apenas o case type de negócio) e não mostra case types do produto como `PegaAccel-GenAI-ChangeRequest` (registrado em `mcp-limitations.md`). Não conclua que o case type falta só porque ele não apareceu ali. Confirme a classe com `search-rules` (`searchText` = `PegaAccel-GenAI-ChangeRequest`, tipo de regra de classe, `allApps` ligado) e, se achar, com `get-rule` usando o `insKey` retornado; para a ação, leia a regra de ação ou o fluxo pelo mesmo caminho. Só pare e registre "não verificado neste ambiente" se essas leituras também não acharem. Se algum não existir, **parar**, informar qual falta e registrar "não verificado neste ambiente" no `status.md`. Sem tentar variações de nome. Depois de conferido, não repetir a cada CR.

## Ordem verificada

1. **Preferência limpa antes do create-case.** `get-application`: `pyBranch` vazio e `pyBranchDevToggle` = false. O CR copia a preferência na criação, e ela tem precedência sobre o `pyBranchID` informado. Se não estiver limpa, pare e peça à pessoa que desligue "Branch development" na UI. Gate G1 de `harness/context/data-object-playbook.md`, seção "Receita principal".
2. **`create-case`** com `caseTypeID` = `PegaAccel-GenAI-ChangeRequest`, **sem content**. Sem retry. Um "sim" por CR, com o ID informado.
3. **`get-assignment`** do passo "Capture Change Request" (ação `pyCaptureChangeRequest`).
4. **`perform-action`** em `pyCaptureChangeRequest`, com:
   - `pyBranchID` = o ID aprovado;
   - `pyLabel` = rótulo do pedido (até 64 caracteres);
   - `pyChangeDescription` = descrição do pedido;
   - `pyToDos` = pendências derivadas do pedido, numeradas.
   Sem retry. Em erro, traga o texto exato e pare.
5. **Leitura (somente leitura):**
   - `get-case-details`: status `Open-Authoring`, `pyBranchID` igual ao aprovado. Ler também `pyBranchSelectInstructions`: se mencionar outra branch como precedente, relatar a divergência e parar.
   - `get-application`: a branch aparece em `pyBranchList` da aplicação.
   - `RULE-RULESET-NAME <APP>_Branch_<ID>` (padrão verificado só na Core; em outra aplicação, lido, não assumido): **ausente é o esperado** (o ruleset nasce na primeira escrita de regra, não no intake). Verificado: `harness/context/mcp-limitations.md`, seção "Criação de branch (caminho oficial)" e ROADMAP, item E9.
6. **Preferência ligada pela pessoa (UI).** Pedir à pessoa que ligue "Branch development" naquela branch, com `pyBranch` = ID e `pyBranchDevToggle` = true. Depois confirmar por `get-application`. O agente não liga a preferência por conta própria (`D_pxSetBranchDevelopmentPreferences` é item de backlog, não verificado).

## Depois

- Os passos de data object ou referência só começam depois do item 6 confirmado.
- Cada escrita de regra exige a preferência ligada no momento da escrita (`harness/context/data-object-playbook.md`, seção "Armadilhas").
- Registrar no `status.md`: CR, ID, pyBranchID lido, ruleset ausente, preferência confirmada.

## Limites

- Não aprovar nem fazer merge.
- Não reutilizar CR de outra história sem a escolha registrada.
- Não escrever em ruleset base.
