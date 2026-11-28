# Receita-alvo: o que o agente interno entregou para BRC-Core-Data-Cidade

Alvo do harness (decisão do Marcelo, 2026-11-15): paridade com o que o agente interno da Pega criou para `BRC-Core-Data-Cidade`. Todos os artefatos abaixo foram lidos com `get-rule` (full) em `Core_Branch_LOCAL002`, salvo indicação.

Convenção: **fato lido** = campo visto na leitura. **não exposto** = o campo não aparece na leitura. Nada aqui foi gerado nem reproduzido.

---

## 1. Views automáticas da classe `BRC-Core-Data-Cidade`

| Regra | Chave | Tipo / template | ruleSet / versão | Operador (rule) | Conteúdo lido |
|---|---|---|---|---|---|
| `pyPrimaryFields` | `RULE-UI-VIEW BRC-CORE-DATA-CIDADE PYPRIMARYFIELDS #20261115T115034.884 GMT` | Rule-UI-View, `DefaultForm`, `pyColumnCount` 2 | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>`; pxCreateOperator não exposto | `pyContent`: uma região `Fields` **sem campos** (`pyContent[0]` vazio). Descrição: "Auto-generated from the pyPrimaryFields section." |
| `pyEdit` | `RULE-UI-VIEW BRC-CORE-DATA-CIDADE PYEDIT #20261115T115036.147 GMT` | Rule-UI-View, `DefaultForm`, 2 colunas | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | Região `Fields` com três campos: `TextInput` em `.pyLabel`; `TextInput` em `.pyApplicationName`; `Dropdown` (picklist associado) em `.pyRouteToWorkbasket` (`pyDeferDatasource` true, `pyListType` associated, placeholder "Select..."). Rótulo "Edit". |
| `pyDataPreview` | `RULE-UI-VIEW BRC-CORE-DATA-CIDADE PYDATAPREVIEW #20261115T115037.179 GMT` | Rule-UI-View (page), template `CasePreview` | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | `caseClass` = `.pxObjClass`; título `.pyGUID`; `showCaseSummary` true; `allowFollowing` true; `showCaseLifecycle` false. Regiões: `Stages` (vazia); `Summary` (referência à view `pySummary`); `Tabs` (DeferLoad `pyDetailsTabContent` rotulado "Details" e DeferLoad `pyDataPulse` rotulado "Pulse"); `Utilities` (vazia). `$dataTypes`: `BRC-Core-Data-Cidade`. |
| `pyDetails` | `RULE-UI-VIEW BRC-CORE-DATA-CIDADE PYDETAILS #20261115T115036.871 GMT` | Rule-UI-View (page), template `ObjectPage` | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | Cabeçalho `.pyGUID`; `caseClass` = `.pxObjClass`; rótulo "Full data view"; `showIconInHeader` true; `showLabel` false. Regiões: `Summary` (referência `pySummary`); `Stages` (vazia); `Todo` (vazia); `Tabs` (DeferLoad `pyDetailsTabContent` "Details" e `pyDataPulse` "Pulse"); `Utilities` (vazia). |
| `Create` | `RULE-UI-VIEW BRC-CORE-DATA-CIDADE CREATE #20261115T122335.314 GMT` | Rule-UI-View, `DefaultForm`, 2 colunas | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | Região `Fields` com quatro itens: referência `pyPrimaryFields` (view, ocultar rótulo); `TextInput` em `.CampoTeste`; `TextInput` em `.pyLabel`; **Data Reference** `ObjectReference` em `.Estado` (`pyDataSource` = `D_EstadoList`, `pyTargetObjectClass` = `BRC-Core-Data-Estado`, `pyContextPage` = `.Estado`, `pyDisplayField` = `.Estado.pyLabel`, `pyValue` = `.Estado.pyGUID`, `pyAllowCreatingRecords` false, combobox, modo single). |

**Parâmetros e referências** (todas as views acima): a classe `BRC-Core-Data-Cidade` aparece como `ruleClass` (ou `pyClassName`) e como `$dataTypes`. Os data pages usados são `D_CidadeList` (lista) e, na referência do `Create`, `D_EstadoList`. Não encontrei parâmetro de data page nas views de Cidade.

---

## 2. Views de `BRC-Core-UIPages`

| Regra | Chave | Tipo / template | ruleSet / versão | Operador | Conteúdo lido |
|---|---|---|---|---|---|
| `Cidade` (ListView) | `RULE-UI-VIEW BRC-CORE-UIPAGES CIDADE #20261115T115029.441 GMT` | Rule-UI-View, `casetypelist`, template `ListView` | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | `referenceList` = `D_CidadeList`; `caseTypeReference` = `BRC-Core-Data-Cidade`; `personalization` true; `grouping` true; `globalSearch` true; `reorderFields` true; `toggleFieldVisibility` true; `showDynamicFields` true; título "Cidade List". Preset `P_Default` (Table) com região `Columns` contendo referência `pyPrimaryFields` (rótulo "Primary fields"). Classe de página: `BRC-Core-UIPages`. |
| `CidadePage` | `RULE-UI-VIEW BRC-CORE-UIPAGES CIDADEPAGE #20261115T115030.866 GMT` | Rule-UI-View, template `OneColumnPage` | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | Região `A` com um **Insight** (`Pega-UI-Content-Insight`): `className` = `BRC-Core-Data-Cidade`, `pyID` = `c7fdf9be-b384-470e-b68c-ced47f75c7b8`, rótulo "Cidade", largura `full`. Rótulo da página "Cidade". |
| Insight `c7fdf9be-…` | `RULE-UI-INSIGHT C7FDF9BE-B384-470E-B68C-CED47F75C7B8 #20261115T115030.121 GMT` | Rule-UI-Insight, `pyInsightType` RAW_TABLE, `pyInsightVisibility` admin | `Core_Branch_LOCAL002` 01-01-01 | pxUpdateOperator `<operador>` | `pyClassName` e `classID`/`className` = `BRC-Core-Data-Cidade`; `pySource` e `defaultListDataView` = `D_CidadeList`; `objectType` Data; `classType` Concrete; `isDefaultWorkList` true; ações: `create` e `edit` e `delete` habilitadas, `import`, `bulkActions` e `reorder` desabilitadas; `personalization` habilitada. Permissões: `Rule-Access-Role-Name` `all` com acesso `view` e `edit`. Filtros, cálculos e colunas vazios. Rótulo "Cidade". |

**Classe e referências:** o Insight e a página `CidadePage` apontam para `BRC-Core-Data-Cidade` e para `D_CidadeList`. A view `Cidade` aponta para `D_CidadeList`.

---

## 3. Landing page `RecordManager` (`BRC-Core-UIPages`)

- Chave: `RULE-UI-VIEW-LANDINGPAGE BRC-CORE-UIPAGES RECORDMANAGER #20261115T115031.417 GMT`. Tipo `Rule-UI-View-LandingPage`, template `TabbedPage`, `pyViewType` landingpage.
- Título "Records Manager", ícone `pi pi-disc-stack-solid`, `pyDefaultHeading` "Records Manager".
- Região `Tabs` (`pyContent[0]`) com **um** item `Pega-UI-Content-Reference` do componente `DeferLoad`:
  - `pyLabel` = **"Cidade"**
  - `pyRuleName` = **`CidadePage`**
  - `pyPromptClass` = `BRC-Core-UIPages`
  - `pyDisplayLabel` = `DeferLoad`
- **Lista fixa:** a aba é escrita no registro. Não é derivada da classe. Não há aba de País nem de Estado.
- **Atualização de 2026-11-16:** a região `Tabs` tem agora duas abas: "Cidade" (`CidadePage`) e "Estados" (`Estados`, `DeferLoad`). A chave do registro continua `#20261115T115031.417 GMT`. Detalhes na seção "Leitura de 2026-11-16" abaixo. Ainda não há aba de País.
- **Onde entra uma nova aba:** a estrutura é uma região `Tabs` com itens `DeferLoad` que apontam para uma página. **Não sei** se uma nova aba é adicionada só incluindo mais um item na região, nem se precisa de outro campo; a leitura não mostra o processo.

---

## 4. Portais: branch x versão anterior

Todos têm `pyCategory` appview. Ver também a seção "não exposto" abaixo.

### WEBPORTAL
- **Branch:** `RULE-PORTAL WEBPORTAL #20261115T115033.491 GMT`, `Core_Branch_LOCAL002` 01-01-01, `pxUpdateOperator` <operador>. `pzOriginalInstanceKey` = `#20260914T144737.057 GMT`.
- **Anterior:** `RULE-PORTAL WEBPORTAL #20260914T144737.057 GMT`, `ruleSet` = `Core` 01-01-01, `pxUpdateOperator` <operador>. `pzOriginalInstanceKey` = `#20230323T133648.562 GMT` (não lida).
- **O que mudou (fato lido, campos comparados):**
  - `pyRuleSet`: `Core` → `Core_Branch_LOCAL002`.
  - `pyPrimaryNavPages`: a anterior tem 4 itens (Home, My work, Explore Data, Dashboards); a branch tem 5, com o quinto sendo o landing page **RecordManager** (`Rule-UI-View-LandingPage`, `BRC-Core-UIPages`, rótulo "Records Manager").
  - `pyNavigationPages`: a branch tem um item (`Rule-HTML-Harness`, `BRC-Core-UIPages`, "Records Manager", `RecordManager`, ícone `pi pi-headline`); a anterior não tem esse campo.
  - Demais campos lidos (descrição, `pyOwner` WebPortal, `pyThemeName` pzBootes, `pyStartPage` Space, `pyPortalPages`, `pyPreferences`) são iguais.
- **Não exposto:** diff campo a campo completo (o checksum muda, mas o conteúdo completo não foi comparado linha a linha).

### DEFAULTMOBILE
- **Branch:** `RULE-PORTAL DEFAULTMOBILE #20261115T115032.862 GMT`, `Core_Branch_LOCAL002` 01-01-01, `pxUpdateOperator` <operador>. `pzOriginalInstanceKey` = `#20260914T144737.057 GMT`.
- **Anterior:** `RULE-PORTAL DEFAULTMOBILE #20260914T144737.057 GMT`, `ruleSet` = `Core` 01-01-01, `pxUpdateOperator` <operador>. `pzOriginalInstanceKey` = `#20230323T133648.562 GMT` (não lida).
- **O que mudou (fato lido):**
  - `pyRuleSet`: `Core` → `Core_Branch_LOCAL002`.
  - `pyIsGeneratedForMobileChannel`: presente e `true` na branch; **ausente** na anterior.
  - `pyPrimaryNavPages`: anterior 4 itens; branch 5, com o landing page **RecordManager**.
  - `pyNavigationPages`: presente na branch (RecordManager); ausente na anterior.
  - Demais campos lidos iguais.

### PEGAEMAILMANAGER
- **Branch:** `RULE-PORTAL PEGAEMAILMANAGER #20261115T115033.299 GMT`, `Core_Branch_LOCAL002` 01-01-01, `pxUpdateOperator` <operador>. `pzOriginalInstanceKey` = `#20230323T133648.556 GMT`, que é a **chave anterior**.
- **Anterior:** `RULE-PORTAL PEGAEMAILMANAGER #20230323T133648.556 GMT`, `ruleSet` = **`Constellation` 01-01-01**, `pxUpdateOperator` **admin.c11ncb**. `pzOriginalInstanceKey` = `#20250613T124017.796 GMT` (não lida).
- **O que mudou (fato lido):**
  - `pyRuleSet`: `Constellation` → `Core_Branch_LOCAL002`.
  - `pyPrimaryNavPages`: anterior 3 itens (Inbox, Explore Data, Dashboards); branch 4, com o landing page **RecordManager** acrescentado.
  - `pyNavigationPages`: presente na branch (RecordManager); ausente na anterior.
  - Demais campos lidos (descrição, `pyOwner` PegaEmailManager, `pyPageClass` MCPReg-C11NCB-UIPages, `pyPortalTemplate` EmailManager, `pyToolBarSettings`) iguais.

**Não exposto:** diff linha a linha de qualquer portal; conteúdo das versões anteriores que não foram lidas (`#…T133648.562`, `#…T133648.556` de origem, `#…T124017.796`).

---

## 5. Artefatos com `BRC-Core-Data-Cidade`, `CidadePage`, `Cidade` ou o Insight (busca por nome e texto completo)

Busca `BRC-Core-Data-Cidade` (texto completo, todas as aplicações): 20 resultados, todos em `Core_Branch_LOCAL002` 01-01-01 ou sem ruleset exposto nas buscas:

- Rule-DataObject `Cidade` (`RULE-DATAOBJECT CIDADE #20261115T115025.966 GMT`).
- Data pages `D_Cidade` (`#20261115T115027.884 GMT`) e `D_CidadeList` (`#20261115T115028.287 GMT`).
- Flow Action `Create` (`BRC-CORE-DATA-CIDADE!CREATE`, `#20261115T115028.766 GMT`).
- Propriedade `Estado` (`#20261115T120552.593 GMT`) e associação `Estado` (`#20261115T120553.388 GMT`).
- Propriedade `CampoTeste` (`#20261115T120705.009 GMT`).
- Relatório `DataTableEditorReport` (`#20261115T115027.484 GMT`).
- ClassMetadata `BRC-Core-Data-Cidade` (`#20261115T115025.442 GMT`).
- Histórico `History-BRC-Core-Data-Cidade` e classe `BRC-Core-Data-Cidade`.
- Insight `c7fdf9be-…` (`#20261115T115030.121 GMT`).
- Views `pyPrimaryFields`, `pyEdit`, `pyDataPreview`, `pyDetails`, `Create`, e páginas `CidadePage` e `Cidade` (`BRC-CORE-UIPAGES`), e landing page `RecordManager` (busca por "Cidade").

Não encontrado: Rule-Portal com o nome da classe; Localization exclusiva de Cidade na busca.

**Operadores:** pxUpdateOperator `<operador>` nas regras lidas com o campo exposto. pxCreateOperator das regras de topo **não exposto** (aparece só dentro de registros de conteúdo, como `pyContent`).

---

## Leitura de 2026-11-16: RecordManager, Estados e ListaDeEstados (somente leitura)

**RecordManager** (`RULE-UI-VIEW-LANDINGPAGE BRC-CORE-UIPAGES RECORDMANAGER`, `Core_Branch_LOCAL002` 01-01-01):
- **Chave atual:** `#20261115T115031.417 GMT`. É a mesma da leitura de 2026-11-15, confirmada por `search-rules`.
- **Região `Tabs`, duas abas (`DeferLoad`, `pyJsonConfig` `{}`):**
  - "Cidade" → view `CidadePage`.
  - "Estados" → view `Estados`.
- **Mudou ou não:** o **conteúdo mudou**. Em 2026-11-15 havia uma aba (Cidade); agora há duas (Cidade e Estados). A **chave não mudou**. A leitura não mostra por que a chave permaneceu igual. **Não sei** se uma gravação deveria gerar chave nova.
- `pxUpdateOperator` = <operador>. `pxUpdateDateTime` **não exposto**. `pzOriginalInstanceKey` **não exposto**.

**Estados** (`RULE-UI-VIEW BRC-CORE-UIPAGES ESTADOS #20261115T203953.257 GMT`, `Core_Branch_LOCAL002` 01-01-01):
- `pxViewType` = tab; template `TabContent`; `pyLabel` = Estados; `pyDescription` = "Auto-generated from the Estados section.".
- **Referencia a view `Cidade`** (tipo `reference`, `ruleClass` BRC-Core-UIPages, rótulo "Cidade List") e **a classe `BRC-Core-Data-Cidade`** (`referenceClass` em `pyJsonConfig` e em `pxViewMetadata`). **Sim, referencia as duas.**
- `pxUpdateOperator` = <operador>. `pxUpdateDateTime` **não exposto**. `pzOriginalInstanceKey` **não exposto**.

**Comparação (mesma leitura):**
- **Cidade** (`RULE-UI-VIEW BRC-CORE-UIPAGES CIDADE #20261115T115029.441 GMT`): sem mudança na chave; `casetypelist`, template `ListView`, `referenceList` = `D_CidadeList`, `caseTypeReference` = `BRC-Core-Data-Cidade`. Não tem view referenciada.
- **ListaDeEstados** (`RULE-UI-VIEW BRC-CORE-UIPAGES LISTADEESTADOS #20261115T123819.011 GMT`): template `ListView`, `caseTypeReference` = `BRC-Core-Data-Estado`, `referenceList` = `D_EstadoList`. **Não tem campo `referenceClass`** e **não referencia nenhuma view**. Leitura completa de 2026-11-15.

**Origem da aba Estados (MCP ou UI):** não verificada.

## Não lido / não exposto

- `pyPrimaryFields` tem região vazia: a leitura não mostra quais propriedades entram nela (`não exposto`).
- Conteúdo de `CidadePage` além do insight: não há outros campos.
- Diff completo dos portais (linha a linha) e das versões anteriores não lidas.
- Como uma nova aba entra no `RecordManager`: não sei.
- Conteúdo do Insight além do que está em `pyContent` (campos de exibição e fonte de dados foram lidos; resultados não).
- Quem criou `CampoTeste` e por que (não inferi).
- A origem do operador `<operador>` como autor do fluxo (não inferi).

---

## Pipeline interno (pzCreateDataType)

Leitura somente leitura (`get-rule` full e `search-rules`), feita em 2026-11-15. Nenhuma activity foi executada, nenhuma regra foi escrita. Só o que está abaixo foi visto na leitura.

### Cadeia de chamadas confirmada

- `pzCreateDataObject` (Pega-Comp-Blueprint 01-01-02, Final). **Passo 10** (Java): descrição "Generate landing page views and add to RecordManager view in portal", campo `pyStepsPreCondition` = `true`, **mas a condição real de entrada é a toggle** `@pxGetPropertyValue(D_pzBlueprintFeatureToggles,"DataObjectInsights")` (verdadeiro → transição "2"; falso → transição "1", com `Prms` "PR"; corrigido em 2026-11-15, ver seção abaixo). Chama `doActivity` de `pzCreateUIPageForData` com `pyClassName` `Rule-Obj-Class` e passa RuleSet, RuleSetVersion, BranchID, Label e ClassName. *(Confirmado em leitura anterior, nesta sessão.)*
- `pzGenerateFields` (Pega-Comp-Blueprint 01-01-02). **Passo 6**: "Call pzGenerateViews", descrição "Generate views (only if constellation app)", precondição `true`. *(Confirmado em leitura anterior, nesta sessão; não relido.)*
- `pzCreateDataType` (Pega-Comp-GenAI 01-26-12) chama `pzCreateDataObject` e `pzGenerateFields`. *(Lido em leitura anterior.)*

### Activities lidas nesta etapa

| Activity | Classe da regra | ruleSet / versão | Chave lida | Passos (ordem, descrição lida) |
|---|---|---|---|---|
| `pzCreateUIPageForData` | `Rule-Obj-Class` | `Pega-Comp-Blueprint` 01-01-02, Final | `RULE-OBJ-ACTIVITY RULE-OBJ-CLASS PZCREATEUIPAGEFORDATA #20251024T182707.293 GMT` | 14 passos: (1) Java "Exit if the params are empty"; (2) Property-Set "Set params to get UI pages class"; (3) Call `pxGetUIPagesClassFromApp` "Get UI pages class"; (4) Java "Set params to create list view"; (5) Call `pzGenerateViewFromFields` "Create list view UIPagesClass.Label"; (6) Obj-Open; (7) Property-Set "Setup embedded field to represent Insight"; (8) Java "[24.2] Create insight and view"; (9) Page-New "Initialize Insight rule page"; (10) Call `pzSaveClipboardInsight` "Create insight"; (11) Java "Create view and add insight created above"; (12) Call `pzSaveRecordManagerLP` "Create RecordManager and add view created above"; (13) Page-Remove "Remove Insight pages"; (14) Activity-Clear-Status. |
| `pzGenerateViews` | `@baseclass` | `Pega-Comp-Blueprint` 01-01-02, Final | `RULE-OBJ-ACTIVITY @BASECLASS PZGENERATEVIEWS #20260420T192834.924 GMT` | 9 passos: Page-New (`TempBuildAppPage`); Call `pzUpdatePrimaryFieldsAndSummaryViews` "Create view - pyPrimaryFields and pyCaseSummary"; Call `pzGenerateCaseCreationView` "Create view - Create; Create DT - AllowedStartingFields"; Call `pzGenerateEditViews` "Create view - pyEdit for case types & data objects"; Call `pzGenerateDetailsViews` "Create view - pyReview for case types & data objects"; Call `pzGenerateHeadersView` "Create view - pyDetails and pyDataPreview for data objects"; Call `pzUpdateReferenceFieldViews` "Update tab list views with primary fields as columns"; Commit; Page-Remove. |
| `pzCreateLocalDataStorage` | `PegaAccel-Task-DataTableEditor` | `Pega-Desktop` 08-26-01, Final | `RULE-OBJ-ACTIVITY PEGAACCEL-TASK-DATATABLEEDITOR PZCREATELOCALDATASTORAGE #20251210T045723.237 GMT` | 20 passos. Descrição da activity: "Generic activity which is used for creating local data storage." Passos com descrição visível: erro se o banco selecionado é PegaDATA ou PegaRULES; "If using an autogen key, run set up for it" (Call `pzSetUpAutogeneratedKey`); validação de chave; Call `pzUpgradeDataTable`; Call `pzSaveDataTable`; "Creates OOTB 'Create flow action'" (Call `pzCreateDefaultAction`). |
| `pxInitializePrimaryFields` | `Rule-Obj-Class` | `Pega-ProcessArchitect` 08-25-01, Final | `RULE-OBJ-ACTIVITY RULE-OBJ-CLASS PXINITIALIZEPRIMARYFIELDS #20250514T173824.421 GMT` | 12 passos. Descrição: "Initializes primary fields for the given class". Passos com descrição visível: sai se já há primary fields na classe atual; "Add description and label if it is a case type and the parent does not have primary fields initialized"; Call-Automation "Set primary fields in current class"; Obj-Open "Open primary fields view"; Call `pxUpdateRecord`. |
| `pzCreateNewDataType` | `Rule-Obj-Class` | `Pega-Desktop` 08-26-01, Final | `RULE-OBJ-ACTIVITY RULE-OBJ-CLASS PZCREATENEWDATATYPE #20250807T090453.558 GMT` | 18 passos. Descrição: "Creates brand new data type". Validações: label vazio, nome de classe vazio, descrição vazia; "Get the real class name to check if it derives from Work- class"; "Configure class with needed settings"; "Skipping setting BranchID param in case of App Studio"; erro se a classe deriva de Work- ("use case designer"); Call `pxValidateKeys`; Call `pxCreateRecord` "Create the class record". |

**Atenção aos nomes:** `pzCreateNewDataType` (Pega-Desktop, cria o registro da classe) é outra activity que `pzCreateDataType` (Pega-Comp-GenAI, do fluxo de authoring). **Não sei** se `pzCreateDataObject` ou `pzCreateDataType` chama `pzCreateNewDataType`: não li o chamador.

### Dados de Data Page de feature toggle

- `D_pzBlueprintFeatureToggles`: encontrado. Chave `RULE-DECLARE-PAGES D_PZBLUEPRINTFEATURETOGGLES #20250408T190501.585 GMT`, ruleSet `Pega-Comp-Blueprint` 01-01-01, Final, `pyRefreshStrategy` never, `pyScope` requestor. Fonte: activity `pzGetBlueprintFeatureToggles` (`@baseclass`, `LoadActivity`). Uso declarado no próprio `pyUsage`: `@pxGetPropertyValue(D_pzBlueprintFeatureToggles,<FeatureName>)`.
- **Valores das toggles: não lidos.** Não executei a data page nem a activity. Nomes de features: não lidos.
- `DataObjectInsights`: **não encontrado** por `search-rules` (`allApps` true, texto "DataObjectInsights"). Não sei se o nome existe com outra grafia.

### Ferramentas MCP (inventário da sessão)

Lista de nomes conforme exposta na sessão. Descrição só onde o schema foi lido nesta sessão.

- **Leitura:** `get-rule` (schema lido: detalhe `summary` ou `full`, chave), `search-rules` (schema lido: `searchText` obrigatório, `allApps`, `matchMode`, `pageSize`, `pageNumber`, `ruleType`, `fullText`), `list-rules`, `list-cases`, `list-casetypes`, `list-application-objects`, `list-available-applications`, `get-application`, `get-case-details`, `get-case-assignments`, `get-assignment`, `get-data-view-metadata`, `get-skill`, `list-skills`, `list-available-authoring-workflows`.
- **Escrita (regras):** `create-rule`, `update-rule`, `copy-rule`, `create-case`, `set-application-alias`, `clear-application-alias`, `switch-application-context`.
- **Execução:** `run-pegaunits`, `run-data-page`, `perform-action`, `trigger-optional-process`. **Schemas não lidos nesta sessão**; nenhum foi chamado nesta etapa. Não sei se `pzCreateUIPageForData` ou `pzGenerateViews` são chamáveis por eles (não testado).

### Não sei / não verificado

- Por que `pzGenerateViews` aparece com `pyStepsPreCondition` = `false` nos dois primeiros passos (pzUpdatePrimaryFieldsAndSummaryViews e pzGenerateCaseCreationView) e vazio nos demais. O significado não foi verificado (não sei se é precondição efetiva ou campo residual).
- Se existe override de `pzGenerateViews` na classe `Pega-Comp-Blueprint` mais específica que `@baseclass` (pesquisa de `PEGABLUEPRINT-DATA-CANDIDATECASETYPES` não concluída).
- Relação de `pzCreateLocalDataStorage` com a tabela dedicada do data object (`pyCreateDedicatedTable`): não verificada.
- Valores de `D_pzBlueprintFeatureToggles` e existência de `DataObjectInsights`.
- Se `pzCreateUIPageForData` escreve `pyJsonConfig` ou apenas views e Insight (não li o conteúdo de `pzSaveRecordManagerLP`).

### Ferramentas de execução (schemas lidos via ToolSearch, 2026-11-15)

- **`run-data-page`**. Descrição (trecho exato): "Run a DX v2 data page by name. Uses GET for dataPageType='page' and POST for dataPageType='list'." Obrigatórios: `dataPage` (string, "Data page name, e.g. 'D_pxGetCaseDetails' or 'D_pxListRules'.") e `dataPageType` (string, "'page' (GET) or 'list' (POST)."). Opcional: `payload`. **Aceita** só leitura de data page. **Não aceita** nome de activity.
- **`perform-action`**. Descrição (trecho exato): "Perform an action on a Pega assignment to update case data and advance the flow." Obrigatórios: `assignmentID` e `actionID` ("The action ID to perform, e.g. 'SubmitChangeRequest'."). Opcionais: `content` (JSON de campos do caso) e `pageInstructions`. **Aceita** executar ação de assignment de um caso. **Não aceita** nome de activity.
- **`trigger-optional-process`**. Descrição (trecho exato): "Trigger an optional stage process on a Pega case." Obrigatórios: `caseID` ("e.g. 'PEGAACCEL PXC-258'") e `processID` ("from the availableProcesses list, e.g. 'pzExecuteWorkflowForAuthoring'"). **Aceita** iniciar processo opcional de um caso. **Não aceita** nome de activity.

Conclusão: nenhuma das três executa uma activity por nome. `pzCreateUIPageForData` e `pzGenerateViews` não são chamáveis por essas ferramentas (verificado pelo schema, não por teste).

### Parâmetros e leituras de `pzCreateUIPageForData` (get-rule full)

- **Parâmetros declarados (`pyParameters`, todos IN, STRING):** `RuleSet` (req "-1", "Ruleset to use to create UI page"); `RuleSetVersion` (req "-1", "Version to use"); `BranchID` (req "0", "BranchID to use"); `Label` (req "-1", "label of the UI page"); `ClassName` (req "-1", "Classname of the case"). Obrigatório = valor `-1` no campo de requisito (leitura do campo; significado de `-1` não verificado).
- **Páginas declaradas (`pyPagesAndClasses`):** `Application` (Rule-Application), `InsightTemplate` (Rule-HTML-Section), `ReferenceListForView` (Embed-Fields), `NewInsight` (Rule-UI-Insight). São páginas criadas/declaradas pela própria activity.
- **Passo 1 (Java, pré-condição "true")**: sai se `param.RuleSet`, `param.Label` ou `param.ClassName` for vazio (`@equals(param.X, "")`).
- **Passo 2 (Property-Set "Set params to get UI pages class")**: `Param.AppName` ← `.pyProductName`; `Param.AppVersion` ← `.pyProductVersion`. A página de origem desses `.pyProductName` / `.pyProductVersion` não foi identificada.
- **Passo 3 (Call `pxGetUIPagesClassFromApp`)**: passa `AppName`, `AppVersion`; retorna `UIPagesClassName` (opcional). Parâmetro `pyPassCurrentParameterPage` "true".
- **Passo 5 (Call `pzGenerateViewFromFields`)**: `FieldsListPage` = `"ReferenceListForView.pyEmbeddedFields"`; `RuleName`, `ClassName`, `Label`, `CaseTypeReference`, `ReferenceList`, `Template` etc. são parâmetros do chamado (17 entradas em `pyStepsParamUI`).
- **Passo 8 (Java)**: pré-condição `@contains(local.vanityBuildName,"24.2")`. Ramo da versão 24.2 (insight e view).
- **Passos 6, 7, 9 a 13**: `Obj-Open` (`OpenClass`, `Lock`, `ReleaseOnCommit`), Property-Set de Insight, `pzSaveClipboardInsight`, `pzSaveRecordManagerLP`. Parâmetros de cada um lidos apenas parcialmente.
- **Campo de tipo/visibilidade da activity:** `pyRuleAvailable` Final; `pyClassName` Rule-Obj-Class; `pyRuleSet` Pega-Comp-Blueprint 01-01-02. `pyMethodStatus`, `pyAuthenticatedOnly` e `pyInputMayStart` **não lidos** nesta activity (foram lidos em `pzGenerateViews`).

### Parâmetros e leituras de `pzGenerateViews` (get-rule full)

- **Parâmetros declarados (`pyParameters`):** um único, `IN`, `STRING`, nome vazio, não obrigatório. `pySystemParameters`: `flowName`, `flowType`, `ReferencePageName`, `ReferenceClass`, `ReferenceInsKey`, `pyDraftMode` (todos de contexto de Flow).
- **Passo `TempBuildAppPage` (Page-New)**: parâmetros de chamado `Model`, `PageList`, `NewClass` (todos "" no valor salvo). Classe de Page-New de `pzGenerateViews`: `NewClass` vazio.
- **Passos Call** (`pzUpdatePrimaryFieldsAndSummaryViews`, `pzGenerateCaseCreationView`, `pzGenerateEditViews`, `pzGenerateDetailsViews`, `pzGenerateHeadersView`, `pzUpdateReferenceFieldViews`): `pyStepsCallParams` contém só `pxObjClass` vazio e placeholder. **Nenhum parâmetro explícito passado** nos valores salvos. Logo, esses passos leem o estado da página de trabalho (`TempBuildAppPage` e a página de referência do contexto), mas **não sei qual propriedade exatamente cada um lê** sem abrir os passos das activities chamadas.
- **Pré-condições**: `pzUpdatePrimaryFieldsAndSummaryViews` e `pzGenerateCaseCreationView` com `pyStepsPreCondition` "false"; `pzGenerateEditViews`, `pzGenerateDetailsViews`, `pzGenerateHeadersView`, `pzUpdateReferenceFieldViews`, `Commit` com "" (vazio). Significado de "false" não verificado.
- **Páginas e propriedades de Primary**: não li `Primary` diretamente. Os nomes de views geradas (pyPrimaryFields, pyCaseSummary, pyEdit, pyReview, pyDetails, pyDataPreview) estão nas descrições dos passos, não em leitura de propriedade.
- **Campo de tipo/visibilidade**: `pyActivityType` ACTIVITY; `pyMethodStatus` Internal; `pyAuthenticatedOnly` "true"; `pyInputMayStart` "false"; `pyRuleAvailable` Final; `pyRuleSet` Pega-Comp-Blueprint 01-01-02; `pyClassName` @baseclass.

### Dependência de estado anterior (pzCreateDataObject / pzGenerateFields)

- **pzCreateUIPageForData**: não depende de estado criado antes. Recebe `RuleSet`, `RuleSetVersion`, `BranchID`, `Label`, `ClassName` do chamador (passo 10 de `pzCreateDataObject`). Cria as páginas que declara (`Application`, `InsightTemplate`, `ReferenceListForView`, `NewInsight`). A tabela de parâmetros vazia faz a saída do passo 1. **Não verifiquei** se `ReferenceListForView.pyEmbeddedFields` é preenchida dentro da activity antes do passo 5; a leitura do passo 4 ("Set params to create list view", Java) não foi aberta em detalhe.
- **pzGenerateViews**: a ordem confirmada é a de `pzGenerateFields` (passo 6 "Call pzGenerateViews" vem depois de `pzBulkCreateFields`, lido em leitura anterior). Isso indica dependência de campos já criados, mas **não verifiquei** que `pzUpdatePrimaryFieldsAndSummaryViews` lê propriedades Primary produzidas por `pzBulkCreateFields`. Não sei se a activity falha sem esse estado.

Pontos que continuam "não sei": significado de `pyParametersParamReq` = "-1"; origem de `.pyProductName` / `.pyProductVersion`; propriedades lidas pelos passos Call de `pzGenerateViews`; significado de `pyStepsPreCondition` "false".

### Passo a passo de `pzCreateDataObject` (PegaBlueprint-Data-CandidateDataObjects, Pega-Comp-Blueprint 01-01-02, Final, 2026-11-15)

Contagem dos passos de topo, na ordem: 1 Page-New (`TempClassPage`); 2 Property-Set (label, nome, propriedades); 3 Call `pzCreateNewDataType`; 4 Call `pxInitializePrimaryFields`; 5 Call `pzAssociateDataTypeWithApplication`; 6 Property-Set (nome da classe de saída); 7 Property-Set (`pyManageRecordEditor`, bancos "Customer Data"); 8 Property-Set (parâmetros de storage local); 9 Call `pzCreateLocalDataStorage`; **10 Java**; 11 Java (status de falha); 12 Page-Set-Messages; 13 Page-Remove (`TempClassPage`).

- **Passo 10** = a chamada de `pzCreateUIPageForData`. É um **Java**, não um Call. Descrição: "Generate landing page views and add to RecordManager view in portal". O Java monta `ParameterPage` com `RuleSet` = `.pyRuleSet`, `RuleSetVersion` = `.pyInitialVersion`, `BranchID` = `tools.getParamValue("BranchID")`, `Label` = `.pyLabel` e `ClassName` = `.pyClassName` da `TempClassPage`, e chama `tools.doActivity` com `pyActivityName` = `pzCreateUIPageForData` e `pyClassName` = `Rule-Obj-Class`. Comentário no código: a chamada fica em Java "to avoid compilation errors when the blueprint component is published to previous patch releases which do not have this activity".
- **Condição do passo 10**: `pyStepsPreCondition` = `true`; `pyStepsPreCondParams` = `@pxGetPropertyValue(D_pzBlueprintFeatureToggles,"DataObjectInsights")`; verdadeiro → "2"; falso → "1" (`Prms` = "PR"). O `DataObjectInsights` é **chave da data page de toggles**, não regra (por isso `search-rules` não o achou).
- **Passo 13** = Page-Remove da `TempClassPage` ("remove page"). **Não é** a chamada de `pzCreateUIPageForData`. O relato de "passo 13" não corresponde a essa chamada.

### Passo a passo de `pzUpdatePortals` (PegaAccel-Task-BuildApplication, Pega-Comp-Blueprint 01-01-02, Final)

- Parâmetros declarados: um único, `IN`, `STRING`, nome vazio, não obrigatório.
- Passos de topo: (1) "Exit if non-constellation app" (pré-condição de saída); (2) Property-Set "For each cloned case type, add landing page" sobre `pyNewAppAPIWorkPage.pyCaseTypesToClone.pxResults` (dentro: Obj-Open, Property-Set, Call `pxCreateUIPageForCase` "Create landing pages", Call `pxCreateCaseRoutings`, Page-Remove); (3) Java "Populate TabsToAdd with reuse data object class names"; (4) Property-Set "For each reuse data object, add tab to Records manager" sobre `TabsToAdd.pxResults`; (5) Call `pzGenerateBlueprintInsights` "Generate all Insight rules + update landing pages"; (6) Call `pzGenerateLogoFromBlueprint` "Generate logo (only for new apps)"; (7) Call `pzGenerateThemeFromBlueprint` "Generate theme (only for new apps)"; (8) Page-Remove "Clean up" de `TabsToAdd`.
- **Chamada de `pzCreateUIPageForData`**: é um **Call** aninhado dentro do loop do passo (4), na `ClassPage` (descrição "Create tab"). `pyPassCurrentParameterPage` = "true". `pyStepsPreCondition` do próprio Call = vazio. O loop roda para cada item de `TabsToAdd`, preenchido pelo Java do passo (3). A saída do passo (1) impede a chamada em apps que não são constellation.
- A chamada não passa `RuleSet`, `Label` etc. explicitamente na leitura. Não sei como os parâmetros chegam à activity (provavelmente pela página de passo; não verificado).

### `pzAddDataType` (Rule-Obj-Class, Pega-Desktop 08-26-01, Final, pyAuthenticatedOnly true, pyMethodStatus Internal)

- Descrição: "Creates brand new data type".
- Parâmetros declarados (`pyParameters`, IN): `Definition`, `RuleSetName`, `RuleSetVersion`, `BranchID`, `Commit` (BOOLEAN), `bReturnPegaDashRS` (BOOLEAN), `FromDesignerStudio` (BOOLEAN), `nonPegatable` (BOOLEAN), `skipSourceConfiguration` (BOOLEAN); todos `pyParametersParamReq` "0". Locais (`pyLocalParameters`): `realclassname`, `classNameReserved` (boolean), `classIdentifier`, `classDescription`, `dataSourceForView`, `caseTypeListLabel`.
- Passos de topo (ordem): 1 Page-Clear-Messages; 2 Property-Set (`pyErrorMessage` padrão); 3 Property-Set (reconstrói `pyClassName` se Express); 4 Property-Set (`pyClassName` com herança Data- quando `pyDerivesFrom` é Work-); 5 Java (valida prefixo px/py/pz); 6 Property-Set (defaults; sai se houver mensagens); 7 Property-Set ("Set definition parameter if this is new", seta `.pyDataTypeAddToAppMode` = "NEW"); 8 Property-Set (move status antes de salvar se Express); 9 Property-Set ("If request comes from Designer Studio set pyDefinitionStatus to empty"); 10 Property-Set; 11 Property-Set-Messages ("restrict add of existing case type", mensagem `pzWorkClassNotAllowed`); 12 Call `pzCreateNewDataType` ("Create the new data type or jump to associate"); 13 Property-Set; 14 Apply-DataTransform; 15 Call `pxInitializePrimaryFields`; 16 Call `pzAssociateDataTypeWithApplication` ("Associate data type with the application"); 17 Property-Set ("Setting the target property to true to enable opening of landing page"); **18 Call `pzCreateUIPageForData`** ("Generate list view, insights and add to RecordManager landing page"); 19 Call `pzLoadDataExplorer` ("To refresh data exp when new data type is created from definition tab"); 20 Property-Set; 21 Page-Remove (`D_pyDataExplorer`); 22 Java; 23 Obj-Delete-By-Handle ("Remove class on error during association with app"); 24 Property-Set ("Reset inskey and definition status").

**Ramo `EXISTING` (`pyDataTypeAddToAppMode` = "EXISTING")**:
- O passo 11 tem a pré-condição `.pyDataTypeAddToAppMode=="EXISTING"` (verdadeiro → "2"; falso → "3"). O passo 11 emite a mensagem `pzWorkClassNotAllowed` (descrição "restrict add of existing case type"). Também tem a pré-condição `@isAncestorOf(tools,.pyClassName, "Work-")` (verdadeiro → "2"; falso → "3").
- O passo 12 (`pzCreateNewDataType`) tem a pré-condição `.pyDataTypeAddToAppMode=="NEW"` (verdadeiro → "2"; falso → "3").
- O passo 17 tem `.pyDataTypeAddToAppMode=="NEW"` (verdadeiro → "2"; falso → "5") e `param.Definition==""` (verdadeiro → "2"; falso → "3").
- O passo 23 (`Obj-Delete-By-Handle`) tem `.pyDataTypeAddToAppMode=="NEW"`.
- **Não sei** onde o valor "EXISTING" é definido. A única atribuição em `pzAddDataType` é "NEW" (passo 7). Não interpretei o efeito de NEW no passo 12 (transições "2"/"3"; semântica não verificada). **Não sei** o que o ramo EXISTING faz além disso, porque não li o que as transições "2"/"3" pulam nem o chamador que define "EXISTING".

**Chamada de `pzCreateUIPageForData` em `pzAddDataType` (passo 18)**:
- `pyStepsPreCondition` = `true`. Condição do passo: `Primary.pyCreateListView==false`; verdadeiro → "1" (`Prms` "EndOfListView"); falso → "2".
- O passo anterior (17) entra com `.pyDataTypeAddToAppMode=="NEW"`. Não sei se a transição "5" pula o passo 18 quando o modo não é NEW. **A condição exata de execução do passo 18 não está resolvida pela leitura.**
- A chamada passa `RuleSet`, `RuleSetVersion`, `BranchID`, `Label`, `ClassName`? Não li os parâmetros do passo 18 (não conferi o `pyParamArray`).

### Quem chama `pzAddDataType` (busca `fullText` e `allApps`, 38 resultados; leitura de 4 candidatos)

- **Flow Action `pzAddDataType`** (`RULE-OBJ-FLOWACTION RULE-OBJ-CLASS PZADDDATATYPE #20240429T152622.025 GMT`, classe Rule-Obj-Class, Pega-Desktop 08-24-51). `pyLocalActionActivity` = **`pzAddDataType`**. Rótulo "Add Data Type". Inclui a seção `pzAddDataType`. **Chama `pzAddDataType` diretamente.** É uma flow action de tela (Pega-Desktop, classe Rule-Obj-Class).
- **Seção `pzAddDataType`** (`RULE-HTML-SECTION RULE-OBJ-CLASS PZADDDATATYPE #20260518T113942.786 GMT`, Pega-Desktop 08-26-01). Rótulo "Add Data Type". Inclui `pzRuleManagementMessages`. **Não chama `pzAddDataType`** (verificado no corpo).
- **Seção `pzCreateDataType`** (`RULE-HTML-SECTION RULE-OBJ-CLASS PZCREATEDATATYPE #20260602T233800.735 GMT`, Pega-SystemArchitect 08-26-01). Uso declarado: "Used to take user inputs like data type name, parent class and other details while creating a new data type." Inclui `pzNewDataType`. **Não chama `pzAddDataType`.**
- **Flow Action `pzCreateDataType`** (`RULE-OBJ-FLOWACTION RULE-OBJ-PROPERTY PZCREATEDATATYPE #20180713T135723.706 GMT`, Pega-SystemArchitect 08-01-01, rótulo "Create New DataType"). `pyLocalActionActivity` = **`pzAddDataTypeWrapper`** (não `pzAddDataType`). Seção `pzCreateDataType`. **Não chama `pzAddDataType` diretamente.** Se `pzAddDataTypeWrapper` chama `pzAddDataType`: **não verificado** (não li o wrapper).
- **Activity `pzAddDataTypeAdvanced`** (`RULE-OBJ-ACTIVITY RULE-OBJ-CLASS PZADDDATATYPEADVANCED #20180713T135412.303 GMT`, Pega-Desktop 08-01-01). Descrição: "Sets Advanced section as expanded by default". Pre-activity do defer load da seção avançada. **Não chama `pzAddDataType`.**
- **Não lidos** (aparecem no `fullText` ou no nome, mas não abri o corpo): `pzAddDataTypeWrapper` (três variantes), `pzCreateDataTypeWrapper`, `pzAppendDataTypeLocalAction`, `pzAssociateDataTypeWithApplication`, `pzOpenDataTypeLandingPage`, `pzCreateDataTypeForGroup`, `pzLoadTypeToBeAdded`, `pzManageDataTypes` (navigação `DATA-PORTAL`), `pzInitializeAddDataTypeModal`, `pzSetIdentifierFromLabel`, `pzRemoveAddDataTypeDP`, `pzAddDataTypeAction`, `pzAddDataTypeToRemove`, D_pzAddDataType e as demais seções. **Não sei** quais deles chamam `pzAddDataType` por nome.

**Tela de App Studio / Data Designer para incluir data object existente:** a flow action `pzAddDataType` (rótulo "Add Data Type", ação local `pzAddDataType`) é a única candidata que li. **Não sei** se é a tela de incluir data object existente. A leitura não mostra a navegação que a abre. O modo `EXISTING` não tem origem verificada na leitura.
