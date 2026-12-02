---
name: pega-data-reference
description: >-
  Cria uma referência (Data reference, registro único) de um data object A para um data object B na branch do ChangeRequest, com o campo nas views pyEdit e pyPrimaryFields. Use quando o pedido for "crie uma referência de A para B".
---

# pega-data-reference

> **Antes de criar qualquer classe, data object ou propriedade:** aplicar o gate de existência (`harness/gates/phase-gates.md`). Se já existe (inclusive em outra branch), parar e perguntar; não criar duplicata.


**Fase:** authoring (fase 5), depois que os dois data objects existem na branch (ver `pega-data-object`).
**Entrada:** data object de origem (A), campo de referência (nome), data object alvo (B), ID da branch.
**Saída:** propriedade de referência em A, campo nas views de criação e edição, releitura de cada regra, relatório final.

Modelo e achados: `harness/context/data-object-playbook.md`, seções **"Cidade → Estado: estado verificado (2026-11-16)"** e **"Referência e grade de Records"**. Não duplicar aqui.

## Pré-requisitos e gates

1. **Escolha de branch** (`harness/gates/phase-gates.md`, "Gate de escolha de branch") e **CR em Open-Authoring** com o `pyBranchID` da branch.
2. **Contexto de escrita:** a aplicação da branch (a escolhida no preflight). O servidor recusa `branchID` que não bate com a preferência do contexto.
3. **Preferência de branch ligada** (`pyBranch` e `pyBranchDevToggle` = true), lida por `get-application` antes da escrita.
4. **Alvo pronto:** B já existe na branch, ou é classe de outro ruleset da pilha (ex.: Core). Verificar as data pages com `list-rules` `Rule-Declare-Pages` (`ownership: stack`, `visibility: all-versions`): precisa existir `D_<B>` de registro único (o `pyDataObject`) e, para o campo de seleção, `D_<B>List`. Se a classe de B não tiver `Name`, escolher com a pessoa uma chave como campo de exibição. Se faltar a data page de registro único ou a lista, a camada correta pode ser outra aplicação (por exemplo, a Core). O gate de camada decide antes do CR: criar na Core exige branch e CR na aplicação Core; a alternativa é seguir sem campo de seleção. Perguntar ao mantenedor por AskUserQuestion. Não verificado: se o runtime aceita a referência sem lista. Verificado em 2026-11-18 (US18034, ver `harness/context/mcp-limitations.md`).
5. **Nada em ruleset base.**
6. **Gate de camada:** aplicar o gate de `harness/gates/phase-gates.md` ("Gate de camada") antes de criar a propriedade. Se a camada certa for outra aplicação, parar antes do CR.

## Modelo de leitura antes de criar

Ler a propriedade de referência modelo já existente (se houver), com `list-rules` `Rule-Obj-Property` por classe (e busca com e sem acento), e `get-rule` full. Exemplo verificado na Core: `Estado` → `País` em Estado (`RULE-OBJ-PROPERTY BRC-CORE-DATA-ESTADO PAÍS #20261116T202333.557 GMT`).

**Não afirmar que a referência modelo não existe sem reler** (lição de 2026-11-16).

## Status verificado

- **Produto → Seção (verificado na Core, LOCAL005, 2026-11-16):** formulário e persistência **verificados pelo mantenedor** em 2026-11-16 (relato do mantenedor; o agente não executou o teste de tela).
- **Não verificados:** `Rule-Obj-Association` e a obrigatoriedade (`Required`) da referência.

## Criação da propriedade (uma tentativa)

`create-rule` com `ruleType` = `Rule-Obj-Property` e `branchID` = a branch:

- `pyPropertyName` e `pyLabel` = nome do campo (ex.: "Estado").
- `pyClassName` = classe de A.
- `pyPropertyMode` = `Page`, `pyPageClass` = classe de B.
- `pyDataRetrievalType` = `AUTOMATIC`, `pyDataObject` = `D_<B>`, `pyDataObjectClass` = classe de B.
- `pyIsReference` = `true`, `pyIsAssociation` = `true`.
- `pyDOParamList` = `[{"pyName": "pyGUID", "pyValue": ".<campo>.pyGUID"}]`.
- `pyDefaultExpression` no formato da referência modelo (`pyWhenChange` com `pyDesignatedClass` = classe de B e `.<campo>.pyGUID`).
- `pzEntryCode` é calculado pelo servidor e deve sair `S*N<classe de B>`. Não enviar.

Em erro: traga o texto exato e pare. Não tente variações.

## Releitura obrigatória

`get-rule` full da propriedade criada. Comparar campo a campo com a modelo: `pyPropertyMode`, `pyPageClass`, `pyDataObject`, `pyDataRetrievalType`, `pyIsReference`, `pyIsAssociation`, `pyDOParamList`, `pyDefaultExpression`, `pzEntryCode`. Diferença em qualquer um: pare e relate. O servidor pode responder sucesso sem gravar.

## Views (pyEdit e pyPrimaryFields)

1. Ler as duas views de A e a referência modelo em outra classe, com `get-rule` full, para copiar o formato.
2. Incluir em cada view um item `Pega-UI-Content-Field-Data-Reference` (combobox), com:
   - `pyDataSource` = `D_<B>List`;
   - `pyDisplayField` = `.<campo>.Name` (a lista de B precisa ter `Name`);
   - `pyValue` = `.<campo>.pyGUID`;
   - `pyTargetObjectClass` = classe de B, `pyMode` = single, `pyType` = Page, `pyAllowCreatingRecords` = false.
3. `update-rule` com `listUpdateMode` = `replace` no `pyContent` da região `Fields`, com a lista completa (os campos existentes mais o novo). Uma tentativa por view.
4. Reler cada view com `get-rule` full. Conferir o campo em `pyContent` e nas camadas `pxViewMetadata`, `pxContextMetadata` e `pxDependencies`. Se só o conteúdo gravar, fazer a segunda atualização de camadas, uma por vez, e relatar.

Não alterar o relatório da grade (ver ressalva abaixo).

## Relatório final

- Tabela: tipo, nome, ruleset, versão, o que mudou em cada regra.
- Avisos do servidor (todos).
- Releitura de cada regra: campos conferidos e divergências.
- Ressalvas, com a marcação "verificado" ou "não verificado":
  - **Grade de Records não mostra referência** (verificado por leitura de `pyListFields`/`pyUIFields` em 2026-11-15). Não verificado: o motivo. Backlog no ROADMAP.
  - **Rule-Obj-Association:** a UI gerou uma para Estado → País; o agente não criou para Cidade → Estado. Não verificado se é necessária.
  - **Obrigatoriedade (Required):** não verificada. Se a UI oferecer a opção, a pessoa usa; se não, registrar como limitação.
  - **Formulário e persistência:** só o caso Estado → País foi verificado pelo mantenedor. Os demais casos ficam "não testados".

## O que é da pessoa

- Ligar a preferência de branch na UI, se estiver desligada.
- Conferir o formulário (campo aparece e aceita escolha) e a persistência reabrindo o registro.
- Criar os registros de exemplo pela UI.

Pedir **um "sim" por referência** antes da primeira escrita, informando:
- a branch (ID);
- a propriedade (nome e classe de origem, e data object de destino);
- as duas views que serão alteradas (`pyEdit` e `pyPrimaryFields`).

Esse "sim" cobre a criação da propriedade e as duas views. Não há "sim" extra para as views.

"Referências sempre pelo agente" define **quem executa**, não **autoriza a escrita**. Não dispensa este "sim".

## Limites

- Sem Activity, sem Validate, sem Declare Expression.
- Não escreve em ruleset base.
- Parar em qualquer erro, sem variações.

### Payload que gravou em `pyEdit` (exemplo verificado na Core: Produto → Seção, LOCAL005, 2026-11-16)

Segunda tentativa, `update-rule` com `listUpdateMode` = `replace`. Resultado: `status: updated`, releitura full conferida. Texto exato enviado em `updates`:

```json
{"pyContent":[{"pxObjClass":"Pega-UI-Content-Region","pyComponentName":"Region","pyDisplayLabel":"Region","pyName":"Fields","pyPromptClass":"BRC-Core-Data-Produto","pyContent":[{"pxObjClass":"Pega-UI-Content-Field-Text","pyComponentName":"TextInput","pyDisplayLabel":"Text (single line)","pyFieldReference":"pyLabel","pyLabel":".pyLabel","pyLabelOption":"field","pyPromptClass":"BRC-Core-Data-Produto","pyValue":".pyLabel","pyValueWithoutAnnotation":".pyLabel"},{"pxObjClass":"Pega-UI-Content-Field-Text","pyComponentName":"TextInput","pyDisplayLabel":"Text (single line)","pyFieldReference":"Name","pyLabel":".Name","pyLabelOption":"field","pyPromptClass":"BRC-Core-Data-Produto","pyValue":".Name","pyValueWithoutAnnotation":".Name"},{"pxObjClass":"Pega-UI-Content-Field-Text","pyComponentName":"TextInput","pyDisplayLabel":"Text (single line)","pyFieldReference":"pyApplicationName","pyLabel":".pyApplicationName","pyLabelOption":"field","pyPromptClass":"BRC-Core-Data-Produto","pyValue":".pyApplicationName","pyValueWithoutAnnotation":".pyApplicationName"},{"pxObjClass":"Pega-UI-Content-Field-Picklist","pyComponentName":"Dropdown","pyDeferDatasource":"true","pyDisplayLabel":"Picklist","pyFieldReference":"pyRouteToWorkbasket","pyIsAssociated":"true","pyJsonConfig":"{\"datasource\":\"@ASSOCIATED .pyRouteToWorkbasket\"}","pyLabel":".pyRouteToWorkbasket","pyLabelOption":"field","pyListType":"associated","pyPlaceholder":"Select...","pyPromptClass":"BRC-Core-Data-Produto","pyValue":".pyRouteToWorkbasket","pyValueWithoutAnnotation":".pyRouteToWorkbasket"},{"pxObjClass":"Pega-UI-Content-Field-Data-Reference","pyAllowCreatingRecords":"false","pyComponentName":"ObjectReference","pyDataSource":"D_SecaoList","pyDisplayField":".Secao.Name","pyDisplayLabel":"Data Reference","pyFieldReference":"Secao","pyLabel":".Secao","pyLabelOption":"field","pyMode":"single","pyPromptClass":"BRC-Core-Data-Produto","pyReferenceComponentType":"Combobox","pyTargetObjectClass":"BRC-Core-Data-Secao","pyTargetObjectType":"data","pyTargetProperty":"Secao","pyType":"Page","pyValue":".Secao.pyGUID","pyValueWithoutAnnotation":".Secao.pyGUID"}]}]}
```

Para outra aplicação, trocar `BRC-Core-Data-Produto` por `<classe-base>-<A>` e `BRC-Core-Data-Secao` por `<classe-base>-<B>`; `D_SecaoList`, `Secao` e `.Secao` por `D_<B>List`, `<campo>` e `.<campo>`. Os nomes de campo e de classe do exemplo são os da Core.

**Causa do erro da primeira tentativa:** a lista de campos foi colocada dentro de um objeto extra em `pyContent[0]`, sem as chaves da região (`pxObjClass`, `pyName`, `pyComponentName`, `pyPromptClass`). A validação recusou com "required property 'pxObjClass' not found" e outras, e nada foi gravado.

**Regra:** `pyContent` é uma lista de **regiões**. Cada região tem `pxObjClass`, `pyComponentName`, `pyDisplayLabel`, `pyName`, `pyPromptClass` e `pyContent` (a lista de campos). O campo de referência vai dentro de `pyContent` da região `Fields`.

## Regras v0.3.2

1. **A referência se verifica pelo comportamento (itens 49a e 66).** Confirme por campos lidos da regra: `pyIsReference`, `pyDataRetrievalType`, `pyDataObject`, `pyDOParamList` (e a fonte Lookup do data object de origem). `pzEntryCode` `S*N` (Page), `L*N` (PageList) e `S!N` (observada, com `pyIsReference=true`) são **informativos**: registre-os, mas "é referência" ou "é cópia" vem dos campos de comportamento e da releitura `full`.
2. **Referência criada pela UI pode sair como cópia (item 54).** Ao pedir ou conferir uma referência feita na UI, avise que pode ter sido gravada como cópia (AUTOMATICNONREF); leia `full` e compare com o modelo antes de seguir.
3. **Propriedade nova exige `pyLabel` (item 67).**
4. **Dado de ambiente (itens 61 e 88).** A referência exibida na view só prova algo com um registro de exemplo. Se o registro não existe, grave "manual" na linha "Dados necessários no ambiente" do `status.md`; o agente não grava registro de data object.
