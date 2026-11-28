# KI-029: passo manual gravou fora da branch do ChangeRequest (Configure source com ruleset 01-01-02)

- **Status:** parcialmente resolvido. Caso LOCAL001 (Estado, 2026-11-13): resolvido, verificado por leitura das regras geradas em `Core_Branch_LOCAL001`, com o relato da tela. Caso LOCAL002 (País, 2026-11-15): **reincidente e aberto**, até haver o cabeçalho `Core [Branch: <ID>]` confirmado pela pessoa (ver "Reincidência")
- **Aplica-se a:** Infinity 26; aplicação com branch de ChangeRequest e uma versão mais nova do ruleset base; Data Designer e Configure source (App Studio)
- **Fase:** authoring
- **Observado em:** 2026-11

## Assinatura
- `Class <Classe> is defined in ruleset Core_Branch_<ID> which is not among the prerequisites for ruleset version Core:01-01-02`
- `Unable to get flow page pzConnectToDataSource`
- `Failure building flow stack; no flow found with subscript pzConnectToDataSource`

## Causa
**Confirmada na tela pelo operador:** a sessão do App Studio não tinha a branch do ChangeRequest selecionada. O Configure source da classe rodou no ruleset base aberto (`Core:01-01-02`), que não tem a branch como pré-requisito, e o flow `pzConnectToDataSource` não está disponível nele.

A leitura pelo MCP não prova a causa. Ela mostra o estado: a branch e a classe estão em `Core_Branch_LOCAL001:01-01-01`, e `Core:01-01-02` não lista a branch entre os pré-requisitos.

## Diagnóstico (nível A, somente leitura)
Feito em 2026-11-13:

1. `get-application` e `get-rule RULE-APPLICATION CORE 01.01.01 (full)`: aplicação `Core 01.01.01`; `pyRuleSetList` = `Core_Branch_LOCAL001:01-01-01`, `Core:01-01`, `BRC:01-01`; `pyBranchList` contém `LOCAL001`.
2. `get-rule RULE-RULESET-VERSION CORE 01-01-02 (full)`: existe, `pyRuleSetVersionEffectiveDate` = 2026-09-14, `pyUpdateOperator` = `operador`, pré-requisitos `Constellation:01-01-01` e `BRC:01-01-01`.
3. `get-rule RULE-RULESET-VERSION CORE_BRANCH_LOCAL001 01-01-01 (full)`: origem `Core`; `pyRequiresRuleSetVersion` = `:` (vazio).
4. Auditoria por nome (`search-rules`, todas as aplicações) das regras de País e de Estado: **todas** em `Core_Branch_LOCAL001:01-01-01` (`D_País`, `D_PaísList`, class metadata, `Rule-DataObject`, classes e históricos, `D_Estado`, `D_EstadoList`). Nenhuma regra dessas nomeadas em `Core` ou `BRC` foi encontrada.
5. Ferramentas do MCP: nenhuma seleciona branch. `set-application-alias` e `switch-application-context` só mudam o roteamento da aplicação. O agente não cria `Rule-RuleSet-Branch` (skill `rules-rule-ruleset-branch`).

**Limite da auditoria:** a busca é por nome. Não há consulta do MCP por data de alteração de regras da base. Uma alteração em regra com outro nome não aparece aqui.

## Correção
- **A (sozinho):** nenhuma escrita. Só diagnóstico.
- **B (com o sim da pessoa):** no App Studio, selecionar a branch `LOCAL001` antes de qualquer passo manual (ver `data-object-playbook.md`, passo 2b). Confirmar o cabeçalho `Core [Branch: LOCAL001]`. Repetir o Configure source da classe.
- **C (só humano):** alterar os pré-requisitos de `Core 01-01-02` ou a versão de `Core`. É mudança no ruleset base, proibida ao agente.

## Prevenção
- `data-object-playbook.md`, seção "Antes de QUALQUER passo manual na tela", e o passo 2b do roteiro: selecionar e confirmar a branch antes de adotar ou configurar.
- Depois de cada passo manual, o agente lê as regras geradas e confere o ruleset (`Core_Branch_<ID>`).

## Resolução (2026-11-13, caso LOCAL001)
- Causa indicada pela tela (relato da pessoa): nenhuma branch selecionada na sessão do App Studio. Não é leitura do MCP.
- Correção aplicada: selecionar a branch `LOCAL001` e repetir a adoção e o Configure source de `BRC-Core-Data-Estado` (passo B). Não houve alteração de ruleset base.
- Resultado: as regras de Estado ficaram em `Core_Branch_LOCAL001:01-01-01` (`D_Estado`, `D_EstadoList`, `Estado` (`Rule-DataObject`), class metadata, relatório `DataTableEditorReport`, histórico). Auditoria por nome: nenhuma regra de Estado em `Core` ou `BRC`.
- Divergência de modelo (não é deste KI): a chave gerada de Estado é `pyGUID`, não `Name` (ver status.md).
- Auditoria da regra de aplicação (2026-11-13, somente leitura): `RULE-APPLICATION CORE 01.01.01` não lista País nem Estado; `pyDataTypeAssociationChangeTime` = `20260914T155048.624 GMT` (anterior à adoção de hoje, sem mudança); `pyBranchList` = `LOCAL001`. `Core 01-01-01` e `Core 01-01-02`: `pyVersionSecure` = `false`, sem senha, `pyRuleAvailable` = `Yes` (abertos). **A adoção não gravou na regra de aplicação.** Limite: a leitura não expõe `pxUpdateDateTime` da aplicação.

## Reincidência (2026-11-15, branch LOCAL002)
- **Informado pelo usuário:** a branch `LOCAL002` aparecia na lista de Records e foi tomada como ativa. O Configure source de `BRC-Core-Data-Pais` falhou com a mesma assinatura. Não li a mensagem de erro; o relato é do usuário.
- **Fato (lido pelo agente, 2026-11-15):** a classe `BRC-Core-Data-Pais` foi criada na branch `Core_Branch_LOCAL002` antes da seleção manual. A seleção da branch na sessão do App Studio é manual e não aparece no MCP.
- **Causa:** a presença da branch na lista não prova que ela está selecionada na sessão. A lista só mostra que a branch existe.
- **Prova correta:** o cabeçalho do data object mostra `Core [Branch: <ID>]` com o ID exato da branch. Só esse cabeçalho libera o passo manual.
- **Correção:** o agente não libera adoção nem Configure source sem a confirmação da pessoa (texto exato do cabeçalho ou print). Ver `data-object-playbook.md`, passo 2b (portão).

## Achado de leitura (2026-11-15): Localization no ruleset base Core 01-01-02
- **Fato (lido por `get-rule` full):** a regra `label pyFieldLabels` (`RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS`, chave `#20261113T201721.609 GMT`) está em `pyRuleSet` = `Core`, `pyRuleSetVersion` = `01-01-02`. Não está na branch `Core_Branch_LOCAL002`.
- **Fato:** a data que consta na chave é **2026-11-13 20:17:21 UTC**, e não 2026-11-15 (data que o pedido supunha). A versão anterior da regra (`pzOriginalInstanceKey`) é de `#20261016T093237.234`.
- **Fato:** a regra contém um bloco `BRC-Core-Data-Pais` com a entrada `Name` → rótulo "Nome". É a única etiqueta de País/Estado/Cidade. Não há entradas `Pais`, `Estado` ou `Cidade`. Os demais blocos são de outras aplicações (TravelNow, ODTBYO, OXH6N5, Enrollment), que vieram de uma regra movida (`pxMoveOriginalRuleSet` = `Enrollment_Branch_adminStudioConst`).
- **Inferência (pelo horário, não verificada):** a alteração coincide com a criação da propriedade `Name` de `BRC-Core-Data-Pais` na branch `LOCAL001`, feita às 20:17:21.445 UTC. A diferença é de 164 ms. A escrita pode ter caído no ruleset base, e não na branch, porque o rótulo do `Name` foi gravado na regra da base.
- **Não verificado:** qual operação gravou esse rótulo; se foi a ferramenta de criação de regra com `changeRequestID` ou a tela, e se a branch estava selecionada naquele momento. O `pxUpdateOperator` é `operador`, o mesmo operador do trabalho. Não há campo que mostre o ChangeRequest de origem.
- **Registro:** a data correta, pela chave, é 2026-11-13 20:17 UTC (inferência de autoria: criação do `Name` de País). Não usar 2026-11-15 como data da alteração.
- **Hipótese não verificada (2026-11-15):** a atualização da regra de Localization (164 ms após a criação da propriedade `Name` de `BRC-Core-Data-Pais`) sugere um efeito colateral automático da criação da propriedade, e não um passo manual. Não verificado: a ferramenta não mostra a origem da escrita. Se confirmado, o risco é a criação de propriedade com `changeRequestID` gravar em ruleset base. Não apagar nem alterar essa regra sem decisão humana.
- **Verificação adotada:** depois de cada `create-rule` de `Rule-Obj-Property`, ler a chave da regra de Localization em `Core 01-01-02` e comparar com `20261113T201721.609 GMT`. Se mudou, avisar a pessoa em uma linha e registrar aqui (ver `data-object-playbook.md`).

## Reconciliação da leitura (2026-11-15, somente leitura)
- **Fato:** `get-rule` de `RULE-DATAOBJECT PAÍS` (sem timestamp e com o timestamp da rodada de 2026-11-13) retornou "Rule not found". `get-rule` de `RULE-CLASSMETADATA BRC-CORE-DATA-PAIS` também retornou "Rule not found". `search-rules` por "PAÍS" e "País" traz só `D_País` e `D_PaísList`. `list-rules` de Rule-DataObject (aplicação Core) e de Rule-ClassMetadata (classe `BRC-Core-Data-Pais`) retorna "No rules found". O mesmo `list-rules` com `BRC-Core-Data-Customer` devolve a ClassMetadata da Core, então a ferramenta funciona.
- **Fato (segunda tentativa, sem acento):** `get-rule` de `RULE-DATAOBJECT PAIS` (com e sem o timestamp de 2026-11-13) retornou "Rule not found". `search-rules` por "PAIS" com tipo Rule-DataObject retornou "No rules found"; com tipo Rule-ClassMetadata, também. A busca geral por "PAIS" traz só as duas classes (`BRC-Core-Data-Pais` e `History-BRC-Core-Data-Pais`). Com ou sem acento, a conclusão é a mesma.
- **Fato:** o `Rule-DataObject` de País existiu na branch `LOCAL001` em 2026-11-13 (`RULE-DATAOBJECT PAÍS`, ruleset `Core_Branch_LOCAL001`). Não existe mais na busca de agora.
- **Conclusão:** a busca **não é conclusiva**. O usuário vê País em Data Objects no App Studio, e a leitura por MCP não encontra o Rule-DataObject nem a ClassMetadata. Pode ser que a lista de Data Objects seja derivada da classe e não de uma regra `Rule-DataObject` separada. Não verificado.
- **Não concluído:** ruleset e versão do Rule-DataObject e da ClassMetadata de País na branch `LOCAL002`, porque nenhuma das duas foi encontrada.

## Verificação
- Antes do passo manual: cabeçalho do data object mostra `Core [Branch: LOCAL001]` (ou o ID da branch em uso).
- Depois: `get-rule` de `D_<Classe>`, `D_<Classe>List`, class metadata, `Rule-DataObject` e classe, todas com `pyRuleSet` = `Core_Branch_LOCAL001`.
- Nenhuma regra nova em `Core` ou `BRC` na auditoria por nome.
