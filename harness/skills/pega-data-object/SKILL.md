---
name: pega-data-object
description: >-
  Cria um data object Pega (classe, data pages, relatório da grade, views, Insight e aba do Records Manager) pela receita principal (create-case + perform-action em pzCollectRuleDefaults), na branch do ChangeRequest. Use quando o pedido for "crie o data object X".
---

# pega-data-object

> **Antes de criar qualquer classe, data object ou propriedade:** aplicar o gate de existência (`harness/gates/phase-gates.md`). Se já existe (inclusive em outra branch), parar e perguntar; não criar duplicata.


**Fase:** authoring (fase 5), depois do plano de authoring aprovado.
**Entrada:** nome do data object, rótulo, descrição e campos (com Name primário por padrão), aplicação-alvo, ID da branch.
**Saída:** data object criado na branch, relatório final (ver "Relatório final").

Procedimento detalhado e passos verificados: `harness/context/data-object-playbook.md`, seção **"Receita principal: create-case + perform-action (VERIFICADA, 2026-11-16)"**. Não duplicar esses passos aqui; seguir a seção.

## Pré-requisitos e gates (todos antes de qualquer escrita)

1. **Escolha de branch:** gate de `harness/gates/phase-gates.md`, seção "Gate de escolha de branch". Sem "branch nova ou reutilizar?" respondido, não avance.
2. **CR e branch:** aplicar a skill `pega-changerequest-branch` (preferência limpa antes do create-case, CR com `pyBranchID`, ruleset da branch ausente até a primeira escrita, preferência ligada pela pessoa na UI). Só depois disso começa o fluxo deste data object.
3. **Contexto de escrita:** a escrita é feita no contexto da aplicação da branch (a escolhida no preflight). O servidor recusa `branchID` que não bate com a preferência do contexto atual (verificado na Core: `D_pxSetBranchDevelopmentPreferences`, mensagem em `mcp-limitations.md`, seção "Contexto da escrita e referência Estado/Cidade").
4. **Preferência de branch ligada:** `pyBranch` = a branch do CR e `pyBranchDevToggle` = true, lidos por `get-application` **antes do create-case e antes de cada perform-action**. Se não estiver, pare e peça à pessoa que ligue na UI.
5. **Nada em ruleset base:** após cada escrita, confirmar que todas as regras estão em `<APP>_Branch_<ID>` (padrão verificado na Core; em outra aplicação, lido, não assumido). Se alguma cair em base, pare e informe ruleset e versão exatos.
6. **Conferência dos nomes da receita (primeiro uso em cada ambiente).** Confirmar por leitura que existem o case type `Pega-Authoring-DataObject`, a ação `pzCollectRuleDefaults` e o case type `PegaAccel-GenAI-ChangeRequest`, com `list-casetypes` e a leitura de ação que o plugin oferecer (`search` ou `get-rule`). Se algum não existir, **parar**, informar qual falta e registrar "não verificado neste ambiente" no `status.md`. Sem tentar variações de nome. Depois de conferido, não repetir a cada data object.
7. **Gate de camada:** aplicar o gate de `harness/gates/phase-gates.md` ("Gate de camada") antes do create-case. Objeto equivalente em camada inferior decide reuso ou criação; a convenção de camada é perguntada por AskUserQuestion, não presumida.

## Fluxo

0. **Nome da classe e rótulo (antes do create-case).** Regra do mantenedor (2026-11-16): **nome sem acento; rótulo com acento.** Nome de classe, data page e propriedade nunca levam acento. O create-case recebe um rótulo sem acento (ex.: "Regiao"), que gera a classe `<classe-base>-Regiao`, onde `<classe-base>` é o `DataClass` da aplicação escolhida (`get-application`; na Core, `BRC-Core-Data`). O rótulo com acento ("Região") é ajustado depois, no passo 4. Informar à pessoa o nome da classe e os rótulos que serão usados, e seguir sem pedir confirmação quando o pedido já trouxer os nomes. Não criar classe com acento no nome.
1. `create-case` com `caseTypeID` = `Pega-Authoring-DataObject`, **sem content**. Sem retry.
2. `get-assignment` do passo `Collect Rule Defaults` e conferir os campos: `pyCandidateObject.pyLabel`, `pyCandidateObject.pyDescription`, `pyCandidateFields` com `pyLabel`, `pyDataType`, `pyDescription`, `pyIsPrimaryField`. Se divergirem do verificado, pare e relate.
3. `perform-action` com `actionID` = `pzCollectRuleDefaults`:
   - `content` **derivado do pedido**: `{"pyCandidateObject": {"pyLabel": "<rótulo>", "pyDescription": "<descrição>"}}`.
   - `pageInstructions` APPEND em `pyCandidateObject.pyCandidateFields`, um item por campo. Padrão: o campo Name com `pyDataType` "Text" e `pyIsPrimaryField` true. Os demais campos vêm do pedido.
   - Sem retry. Em erro, traga o texto exato e pare.

4. **Rótulos visíveis com acento (depois da leitura).** Para cada rótulo que a pessoa vê e que está sem acento, aplicar `update-rule` em **uma** regra por vez, com releitura `get-rule` full depois de cada uma. Em erro, traga o texto exato e pare.
   - **Aceitos por `update-rule` (verificado na Core, experimento de Região, 2026-11-16, LOCAL004):** `Rule-Declare-Pages` (data pages `D_<Nome>` e `D_<Nome>List`, campo `pyLabel`); `Rule-UI-View` (lista, campo `pyLabel` ou `pxViewMetadata`; `pyJsonConfig` não foi atualizado, ver playbook); `Rule-Obj-Class` (`pyLabel` da classe).
   - **Recusados por `update-rule` (verificado):** `Rule-DataObject` ("rule type 'RULE-DATAOBJECT' is not supported by update-rule") e `RULE-UI-INSIGHT` (mensagem: "rule type 'RULE-UI-INSIGHT' is not supported by update-rule"). Esses rótulos ficam sem acento pelo MCP.
   - **Recusados também: a landing do Records Manager** (`RULE-UI-VIEW-LANDINGPAGE`, tipo fora da lista; verificado em 2026-11-16). O rótulo da aba fica no `pyContent` dessa landing e não é ajustado pelo MCP.
- **Criados pela receita (verificado no caso PXDO-2, Cidade):** o Insight, a aba do Records Manager, as views `pyEdit`, `pyPrimaryFields`, `pyDataPreview` e `pyDetails`, a view de lista e a página de UI (`CidadePage`). Esses itens são criados pela receita; não há passo manual para criá-los. Fonte: `harness/context/data-object-playbook.md`, seção "Receita principal", e a lista "Regras criadas" da seção "Cidade pelo agente interno".
- **Flow action `Create`: criada pela receita (verificado em País, Estado, Cidade e Seção, na branch).** Para ler, usar `list-rules` por `ruleType` e `ruleName`; `list-rules` por classe não a traz (ver `harness/context/data-object-playbook.md`, seção "Conjunto nativo de regras por data object", "Lacuna de leitura").
- **O que não dá pelo MCP é ajustar o rótulo** desses itens. `update-rule` recusa `Rule-DataObject`, `RULE-UI-INSIGHT` e `RULE-UI-VIEW-LANDINGPAGE`. Para esses rótulos, e para as camadas `pyJsonConfig` e `pySaveOptionClassLabel`, relatar "pela UI" ou "não verificado" na tabela final. Lista de pendências: `harness/context/data-object-playbook.md`, seção "Região e Município".

## Leitura depois (todas as regras no ruleset da branch)

Ler com `get-rule` (detail full quando indicado). Conferir em cada uma o ruleset e a versão:

- Classe `RULE-OBJ-CLASS <CLASSE>`: `pyKeyDefList` = `pyGUID`, `pyAutogeneratedKey` = true, `pyCreateDedicatedTable` = true.
- Histórico, Rule-DataObject, class metadata.
- Data pages: `D_<Nome>` (savable, parâmetro `pyGUID`, fonte ObjOpen) e `D_<Nome>List` (lista). Ler **ambas com `get-rule` detail full**, sem resumo.
- Relatório `DataTableEditorReport`: `Name` em `pyListFields` e em `pyUIFields` (visível). A propriedade `Name` também em full (`get-rule` detail full).
- Views automáticas `pyPrimaryFields`, `pyEdit`, `pyDataPreview`, `pyDetails`; flow action `Create` (`RULE-OBJ-FLOWACTION <CLASSE> CREATE`, lida por `list-rules` com `ruleType` e `ruleName`, não por classe); views de UI (lista e página); Insight; landing `RecordManager` com a aba.

Achados de leitura registrados: `harness/context/data-object-playbook.md`, seções "Receita principal" e "Cidade → Estado: estado verificado".

## Relatório final (formato usado)

- Tabela: tipo, nome, ruleset, versão, o que foi criado ou alterado.
- Avisos devolvidos pelo servidor: relatar todos, mesmo com sucesso.
- Diferenças em relação ao conjunto verificado (ex.: nome da classe com acento, view `Create` ausente), com "não verificado" onde não houver leitura.
- Lista do que não foi lido em full.

## O que é da pessoa (não é do agente)

- Ligar a preferência de branch na UI, se estiver desligada (gate 4).
- Conferir a tela: Data Objects, grade de Records, views no UX, aba no Records Manager.
- Criar registros de exemplo pela UI (o agente não cria registros de dados).
- Qualquer passo manual que o agente não consiga ler (sem verificação, o agente diz "não verificado").

Pedir o "sim" da pessoa **antes do create-case**, com o ID da branch informado. Um "sim" por data object.

Esse "sim" cobre o create-case, o perform-action e os `update-rule` de rótulo dos passos desta skill (classe, data pages `D_<Nome>` e `D_<Nome>List`, view de lista, quando o tipo for aceito). Ao pedir o "sim", avisar a pessoa disso, para ela saber o que está autorizando.

## Limites

- Não escreve em ruleset base.
- Não inventa valores de `pyDataType` além de "Text" (não verificado).
- Não cria referência entre data objects: para isso, usar `harness/skills/pega-data-reference/SKILL.md`.
- Não tem ferramenta de exclusão: remoção só pela UI, com aprovação.
