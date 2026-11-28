# Limitações do MCP Pega Infinity Authoring (consolidado)

Data de consolidação: 2026-11-16. Fonte: `mcp-authoring-limits.md`, `internal-agent-data-object-recipe.md`, `ROADMAP.md` e as KIs citadas. Nada foi corrigido nem testado de novo para esta consolidação.

**Status usado em cada item:**
- **verificado**: visto em mensagem de erro, schema, descrição de ferramenta ou leitura de regra (`get-rule`, `search-rules`).
- **relato do operador**: informado pela pessoa, não reproduzido pelo agente.
- **não verificado**: hipótese ou conclusão sem evidência suficiente.

Cada item traz: descrição, evidência, data, status, efeito no harness e contorno atual.

---

## 1. Tipos de regra

### 1.1 `create-rule` recusa tipos fora da lista registrada
- **Descrição:** `create-rule` só cria tipos com suporte de builder registrado.
- **Evidência:** erro de 2026-11-15, ao tentar `Rule-UI-Insight`: "rule type 'Rule-UI-Insight' is not supported by create-rule. Supported types: [...]". Descrição do schema: "Only rule types with registered builder support can be created."
- **Lista de tipos aceitos (copiada do erro, 2026-11-15):** Rule-Test-Unit-Case, Rule-Service-MCP, Rule-AI-Agent, Rule-Obj-Corr, Rule-Obj-Flow, Rule-Test-Application-Case, Rule-RuleSet-Branch, Rule-Notification, Rule-Obj-When, Rule-Obj-Model, Rule-Connect-GenerativeAI, Rule-Obj-Report-Definition, Rule-Obj-AttachmentCategory, Rule-Obj-FlowAction, Rule-UI-View, Rule-Declare-Pages, Rule-Obj-CaseType, Rule-Obj-Class, Rule-ClassMetadata, Rule-CorrType, Rule-Obj-Activity, Rule-Obj-ServiceLevel, Rule-Obj-Property, Rule-Test-Application-BusinessAction, Rule-Declare-DecisionTable, Rule-Obj-FieldValue, Rule-Async-JobScheduler, Rule-Obj-Validate, Rule-Async-QueueProcessor, Rule-Connect-REST, Rule-Edit-Validate, Rule-AI-Tool.
- **Status:** verificado.
- **Data:** 2026-11-15.
- **Efeito no harness:** `Rule-UI-Insight`, `Rule-UI-View-LandingPage` (tipo do `RecordManager`) e `Rule-DataObject` não entram por `create-rule`. `Rule-Obj-Association` também não aparece na lista. Por isso a adoção de data object e o Insight ficam manuais.
- **Contorno atual:** manual no App Studio/Data Designer (ver `data-object-playbook.md`, "Camada de manutenção").

### 1.2 `update-rule` só altera tipos registrados no builder
- **Descrição:** "Only rule types registered in the builder registry are supported. Cannot rename rules."
- **Evidência:** descrição do schema de `update-rule`, lida em 2026-11-15.
- **Status:** verificado (descrição). Não testado para `Rule-UI-View-LandingPage` nem `Rule-UI-Insight`.
- **Efeito:** não sei se o `RecordManager` ou um Insight pode ser alterado pelo MCP.
- **Contorno atual:** nenhum confirmado.

### 1.3 `update-rule` rejeita ou remove campos auto-derivados
- **Descrição:** "Auto-derived fields are rejected or stripped automatically."
- **Evidência:** descrição do schema, 2026-11-15.
- **Status:** verificado (texto). **Não sei** quais campos são auto-derivados. Não confirmei se `pxViewMetadata` e `pxContextMetadata` são editáveis.
- **Efeito:** views criadas pelo MCP podem ficar sem metadados de tela (ver 5.2).

### 1.4 Rule-Obj-Class com aviso de schema
- **Descrição:** `create-rule` avisou que `pyCreateTableForDataTable` não está declarada no schema de `Rule-Obj-Class`. A propriedade foi gravada como true.
- **Evidência:** aviso do `create-rule` em `BRC-Core-Data-Pais`, 2026-11-15, na branch `Core_Branch_LOCAL002`.
- **Status:** verificado (aviso). **Não sei** se o aviso afeta a tabela.
- **Contorno atual:** nenhum. Conferir a tabela após o Configure source.

### 1.5 PegaUnit não cobre Rule-Obj-Validate
- **Descrição:** a lista de tipos testáveis (`pyRuleUnderTestType`) não inclui `Rule-Obj-Validate`.
- **Evidência:** `get-skill rules-rule-test-unit-case`, 2026-11-13.
- **Status:** verificado.
- **Efeito:** Validate vira teste manual. Validate dentro de Activity é coberta indiretamente.

### 1.6 Declare Expression com parâmetro de data page sem exemplo documentado
- **Descrição:** o catálogo tem exemplo de Declare Expression sem parâmetro; não há exemplo com `D_X[Param]`.
- **Evidência:** leitura do catálogo, 2026-11-13.
- **Status:** verificado (ausência de exemplo no catálogo). Não verificado na plataforma.
- **Efeito:** a regra depende de teste PegaUnit (experimento E5 em `ROADMAP.md`).

---

## 2. Ferramentas de execução

### 2.1 `run-data-page`, `perform-action` e `trigger-optional-process` não executam activity por nome
- **Descrição (texto exato):**
  - `run-data-page`: "Run a DX v2 data page by name. Uses GET for dataPageType='page' and POST for dataPageType='list'." Obrigatórios: `dataPage`, `dataPageType`.
  - `perform-action`: "Perform an action on a Pega assignment to update case data and advance the flow." Obrigatórios: `assignmentID`, `actionID`.
  - `trigger-optional-process`: "Trigger an optional stage process on a Pega case." Obrigatórios: `caseID`, `processID`.
- **Evidência:** schemas lidos via ToolSearch, 2026-11-15.
- **Status:** verificado.
- **Efeito:** `pzCreateUIPageForData` e `pzGenerateViews` não são chamáveis por essas ferramentas. Também não há ferramenta que chame activity de data object.
- **Contorno atual:** nenhum pelo MCP. Ver a receita, seção "Ferramentas de execução".

### 2.2 `run-data-page` com nome adivinhado
- **Descrição:** data page com nome chutado retorna erro.
- **Evidência:** `Error_Data_View_Not_Found` (404), KI-009, resolvida.
- **Status:** verificado.
- **Contorno atual:** usar o nome exato, lido antes por `get-rule`.

### 2.3 `list-skills` não prova login
- **Descrição:** `list-skills` responde sem autenticação.
- **Evidência:** KI-003, resolvida.
- **Status:** verificado.
- **Contorno:** o preflight testa o login por outra chamada.

### 2.4 Versão da plataforma não exposta por ferramenta de leitura
- **Evidência:** KI-008, contornada.
- **Status:** verificado.
- **Contorno:** confirmar a versão pela tela ou pela documentação da aplicação.

---

## 3. Criação de caso

### 3.1 `create-case` exige a classe do caso e um `content` com formato conhecido
- **Descrição:** `caseTypeID` obrigatório, "fully qualified case type class name"; `content` opcional (JSON), "Optional JSON object with additional case data, e.g. {\"processID\": \"pyStartCase\", \"parentCaseID\": \"WORK-1\"}. Omit to create a case with default values."
- **Evidência:** schema, 2026-11-15.
- **Status:** verificado (schema).
- **Efeito:** o formato de `content` do case type `Pega-Authoring-DataObject` não é conhecido.

### 3.2 Tentativas de criar o caso de data object (TesteE8)
- **Evidência (2026-11-15, nenhum caso criado):**
  1. `caseTypeID` = `RULE-OBJ-CASETYPE PEGA-AUTHORING-DATAOBJECT PYDEFAULT #20261021T081025.581 GMT` → `Error_Invalid_Inputs_caseTypeID`, "Unable to create case due to a missing case type".
  2. `caseTypeID` = `PEGA-AUTHORING-DATAOBJECT PYDEFAULT` → mesmo erro.
  3. `caseTypeID` = `Pega-Authoring-DataObject` → `Error_Invalid_Inputs_content`, "Invalid request data".
  4. `caseTypeID` = `PEGA-AUTHORING-DATAOBJECT` → mesmo erro de conteúdo.
  5. Tentativa única autorizada, com `pyCandidateObject` no `content` → `Error_Invalid_Inputs_content`.
- **Status:** verificado.
- **Efeito:** o agente não cria data object por esse caminho.
- **Contorno atual:** nenhum confirmado.

### 3.3 Chave de `get-case-details`
- **Evidência:** `get-case-details` com `PEGAACCEL PXDO-1` → "Unable to open an instance". A chave correta é `PEGA-AUTHORING PXDO-1`.
- **Status:** verificado.

### 3.4 Case type com escopo declarado e tipo `reference` aceito
- **Evidência:** case type `PEGA-AUTHORING-DATAOBJECT PYDEFAULT` (`#20261021T081025.581 GMT`, `Pega-Comp-GenAI` 01-26-13): "Use for new reusable data types with scalar fields only — not for connecting to an API, modifying an existing data object, or configuring identifiers." A lista de `pyDataType` aceitos inclui `reference`.
- **Status:** verificado (texto lido). O caso `PXDO-1` foi concluído com campo `reference` (`Estado`). Não sei por que o escopo e a lista divergem.
- **Efeito:** não se pode usar o escopo como garantia de que `reference` funciona.

### 3.5 Forma sem timestamp não resolve como case type
- **Evidência:** `PEGA-AUTHORING-DATAOBJECT PYDEFAULT` retorna "missing case type"; só a chave com timestamp foi encontrada.
- **Status:** verificado. **Não sei** o motivo.

---

## 4. Branch

### 4.1 `changeRequestID` decide o ruleset da escrita
- **Descrição:** a escrita com `changeRequestID` vai para a branch do ChangeRequest. O `ruleSet` não precisa ser passado.
- **Evidência:** `create-rule` de `BRC-Core-Data-Pais` em `PEGAACCEL PXC-5` gravou em `Core_Branch_LOCAL002` 01-01-01, 2026-11-15.
- **Status:** verificado.
- **Efeito:** o MCP só garante a branch nas escritas dele.

### 4.2 MCP não seleciona a branch da sessão do App Studio
- **Descrição:** nenhuma ferramenta seleciona a branch da sessão. `set-application-alias` e `switch-application-context` só roteiam a aplicação.
- **Evidência:** descrições das ferramentas, 2026-11-13 (registrado no playbook).
- **Status:** verificado (descrições).
- **Efeito:** passos manuais (adotar, Configure source, criar registros) podem gravar no ruleset aberto da base se a branch não estiver selecionada.
- **Contorno atual:** pessoa confirma o cabeçalho `Core [Branch: <ID>]` antes do passo manual (portão 2b do playbook).

### 4.3 Reincidência: Configure source gravou na base sem branch selecionada
- **Evidência:** KI-029, reincidente em 2026-11-15. Erro: "Class ... is defined in ruleset Core_Branch_<ID> which is not among the prerequisites for ruleset version Core:01-01-02" e "Unable to get flow page pzConnectToDataSource".
- **Status:** verificado (erro registrado). A causa (sessão sem branch) está registrada na KI.
- **Contorno atual:** portão 2b.

### 4.4 Resíduo de branch removida
- **Evidência:** KI-030, aberta. Após apagar uma branch de teste, regras continuaram na busca, e `History-` permaneceu. **A causa não está verificada.**
- **Status:** verificado (sintoma). Não verificado (causa).

### 4.5 Ruleset de base aberto
- **Evidência:** `Core` 01-01-01 e 01-01-02 e `BRC` 01-01-01 com `pyVersionSecure` = false, leitura de 2026-11-15.
- **Status:** verificado.
- **Efeito:** o agente não trava nem destrava ruleset. Trava é decisão humana (ver `data-object-playbook.md`).

### 4.6 Branch gravada em minúsculas no registro
- **Evidência:** `Rule-RuleSet-Branch` com `pyRuleSet` = `local002`, enquanto as regras gravam `Core_Branch_LOCAL002`. Marco 1, 2026-11-15.
- **Status:** verificado (observação). **Não sei** se é normal.

---

## 5. Views geradas pelo MCP

### 5.1 View de lista criada pelo MCP não aparece em Other Views
- **Descrição:** `create-rule` cria `Rule-UI-View` `casetypelist`/`ListView`. Exemplo: `Pais`, chave `RULE-UI-VIEW BRC-CORE-UIPAGES PAIS #20261115T132516.585 GMT`, `Core_Branch_LOCAL002` 01-01-01.
- **Evidência:** verificação em tela. A view criada pelo MCP **não aparece** em UX > Other Views > List do data object. A criada pela UI (`Lista de Estados`) aparece.
- **Data:** 2026-11-15.
- **Status:** verificado em tela (fato). **Causa não determinada.**
- **Efeito:** a lista de País não aparece no objeto.
- **Contorno atual:** passo manual de lista (relato do operador: abrir o objeto, UX, Other Views, List, Create).

### 5.2 Diferença de campos entre view do MCP e view da UI
- **Evidência:** `get-rule` full de `Pais` x `ListaDeEstados`, 2026-11-16 (ver `ROADMAP.md`, pendência ii).
  - `Pais` não tem `pxViewMetadata`, `pxContextMetadata`, `pxDependencies`, `pxSecurityData`, `pyHasViewDivergedFromSection`, `pySortDateCircumWithinRSMajor`, `pzIndexCount`, `pyPagesAndClasses` e `personalizationId`.
  - `Pais` tem `showDynamicFields` e a coluna de referência `pyPrimaryFields` no `pyJsonConfig`.
  - Ambas têm `pxUpdateOperator` operador, `pxViewType` casetypelist, `pyTemplateName` ListView.
  - `pxCreateDateTime`, `pxCreateOperator`, `pxCreateOpName`, `pxCreateSystemID` não aparecem nas duas leituras.
- **Status:** verificado (leitura). A relação entre essas diferenças e a falta na lista não está verificada.
- **Correção registrada:** a ressalva anterior dizia que `Pais` não tinha `personalization`, `grouping` etc. Isso estava errado: os flags estão no `pyJsonConfig`.

### 5.3 Insight (`Rule-UI-Insight`) não criado pelo MCP
- **Evidência:** recusa do `create-rule` (ver 1.1).
- **Status:** verificado.
- **Efeito:** a página `<X>Page` (OneColumnPage com Insight) não sai pelo MCP.
- **Contorno atual:** manual, aguardando relato do operador.

### 5.4 Landing page `RecordManager` não criada pelo MCP
- **Evidência:** `Rule-UI-View-LandingPage` não está na lista de `create-rule` (ver 1.1).
- **Status:** verificado (lista). Atualização por `update-rule`: não testada.
- **Estado observado (2026-11-16):** chave `#20261115T115031.417 GMT`, duas abas `DeferLoad` ("Cidade" → `CidadePage`; "Estados" → `Estados`). A chave não mudou, mas o conteúdo mudou. **Não sei** por quê.
- **Efeito:** País não tem aba.

### 5.5 Skill de landing page usa outro tipo
- **Evidência:** skill `Landing Page View` (catálogo) mostra `Rule-UI-View` com `pxViewType` "landingpage" e template `WideNarrowPage`. O `RecordManager` é `Rule-UI-View-LandingPage` com `TabbedPage`.
- **Status:** verificado (leitura da skill). **Não testado** nesta base.
- **Efeito:** não sei se o caminho da skill serve para o `RecordManager`.

### 5.6 Campos obrigatórios de views exigem três superfícies
- **Evidência:** skill `rules-rule-ui-view`: "Always update pyContent, pxViewMetadata, and pxContextMetadata together." Para campos obrigatórios, `pyRequiredOption` em `pyContent` e `required` em `pxViewMetadata` devem ir juntos.
- **Status:** verificado (texto da skill). Não testado nesta base.

### 5.7 Propriedade antes da view
- **Evidência:** skill `rules-rule-ui-view`, "Property-First Orchestration": criar cada `Rule-Obj-Property` antes da view que a referencia.
- **Status:** verificado (texto da skill).

---

## 6. Fluxos do agente interno

### 6.1 Fluxo "Data Object Authoring" não aparece no MCP
- **Descrição:** o agente interno informou o fluxo. `list-available-authoring-workflows` lista só dois itens: `PegaAccel-AI-Work-Update-Flow` (Flow) e `PegaAccel-AI-Work-Update-Toggle` (Toggle).
- **Evidência:** lista lida em 2026-11-15.
- **Status:** verificado (lista). **Causa não determinada.** Não sei se depende de permissão, versão ou aplicação.
- **Efeito:** nenhum fluxo guiado de data object está disponível pelo MCP nesta sessão.
- **Contorno atual:** caminho manual (Data Designer) e `create-rule` para o restante.

### 6.2 Escopo declarado do fluxo (informado, não verificado)
- **Descrição:** "scalar fields only, not for connecting to an API, modifying an existing data object, or configuring identifiers".
- **Status:** o texto do case type foi lido (3.4). O comportamento do fluxo não foi testado.

### 6.3 Pipeline interno: `pzCreateDataObject`, `pzCreateDataType`, `pzGenerateFields`
- **Evidência:** leitura de regras (receita, 2026-11-15).
  - `pzCreateDataObject` exige `AppName`, `AppVersion`, `rsName`, `rsVersion`; `branchID` tem padrão "0".
  - `pzCreateDataType` passa literais vazios para esses parâmetros. Como são preenchidos em tempo de execução: **não verificado**.
  - `pzCreateUIPageForData` é chamada no passo 10 de `pzCreateDataObject` (Java, `doActivity`), com a condição da toggle `DataObjectInsights`.
- **Status:** verificado (regras lidas). Execução: não verificada.

### 6.4 Toggle `DataObjectInsights` sem valor
- **Evidência:** relato do operador: sem permissão (403). O valor não foi lido. A data page `D_pzBlueprintFeatureToggles` existe; `DataObjectInsights` não é regra.
- **Status:** relato do operador. Não reproduzido.

### 6.5 Data object criado pelo fluxo do agente interno (Cidade)
- **Evidência:** relato do operador, e leitura dos artefatos em `Core_Branch_LOCAL002`: classe, histórico, ClassMetadata, data pages, views, Insight, `RecordManager` e portais.
- **Status:** relato do operador + verificado (leitura dos artefatos). Não gerou a propriedade `Estado` (referência) e não retornou erro.
- **Efeito:** a paridade com o agente interno é o alvo do harness (ver `ROADMAP.md`).

### 6.6 Skill declara que o agente não cria data object
- **Evidência:** skill `methodology-case-data-modeling`: "Creating Data Objects is not supported through the agent. This operation must be performed directly in the Data Designer in App Studio."
- **Status:** verificado (texto da skill).
- **Efeito:** o harness usa `create-rule` para a classe, mas a adoção continua manual. Conflito entre a skill e o que o agente interno informou. Resolve-se pela leitura das regras reais, não pela skill.

---

## Inventário de ferramentas (nomes lidos na lista da sessão, 2026-11-15)

> **Histórico (não é a referência atual):** plugin 0.0.x. A referência atual é o plugin público 0.2.2 (seção "Plugin público 0.2.2").

- **Leitura:** `get-rule`, `search-rules`, `list-rules`, `list-cases`, `list-casetypes`, `list-application-objects`, `list-available-applications`, `get-application`, `get-case-details`, `get-case-assignments`, `get-assignment`, `get-data-view-metadata`, `get-skill`, `list-skills`, `list-available-authoring-workflows`.
- **Escrita de regra:** `create-rule`, `update-rule`, `copy-rule`.
- **Caso e roteamento:** `create-case`, `set-application-alias`, `clear-application-alias`, `switch-application-context`.
- **Execução:** `run-data-page`, `perform-action`, `trigger-optional-process`, `run-pegaunits`.
- **Schema lido nesta sessão:** `get-rule`, `search-rules` (`searchText` obrigatório; `allApps`, `matchMode`, `pageSize`, `pageNumber`, `ruleType`, `fullText`), `run-data-page`, `perform-action`, `trigger-optional-process`, `create-rule`, `update-rule`, `copy-rule`, `create-case`.
- **Descrição não lida:** as demais.

---

## Verificação de 2026-11-16: versão, ferramentas e tipos aceitos (somente leitura)

> **Histórico (não é a referência atual):** plugin 0.0.12-SNAPSHOT do canal interno. A referência atual é o plugin público 0.2.2 (seção "Plugin público 0.2.2").

- **Versão instalada:** `0.0.12-SNAPSHOT` (`installed_plugins.json`, entrada `pega-infinity-authoring@Pega`, instalada em 2026-06-15). Só há essa pasta na cache. **Não encontrei perfil isolado nem versão mais nova instalada.** Não consegui confirmar que o plugin foi atualizado; a sessão atual usa o mesmo plugin do registro acima.
- **Release citado no marketplace local:** `releaseTag=0.0.11` (`BUILD_INFO.txt`). Não é a versão instalada.
- **Ferramentas (26, mesmos nomes do inventário acima; schema e descrição lidos via ToolSearch):**
  - `get-rule`: lê uma regra pela chave; `detail` = summary (padrão) ou full.
  - `search-rules`: busca regras por texto; `fullText`, `allApps`, `matchMode`, `ruleType`, `pageSize`, `pageNumber`.
  - `list-rules`: lista regras por `ruleType` obrigatório; filtros de classe, nome e aplicação; paginação.
  - `list-cases`: lista instâncias de uma classe de trabalho (`objClass` obrigatório).
  - `list-casetypes`: lista case types da aplicação, com processos iniciais.
  - `list-application-objects`: lista objetos de caso e de dados; `type` = case ou data.
  - `list-available-applications`: lista aplicações disponíveis ao operador, com alias.
  - `get-application`: lê a aplicação padrão ou a indicada (`appName`, `appVersion`).
  - `get-case-details`: lê o clipboard completo de um caso por `pzInsKey`; não traz histórico.
  - `get-case-assignments`: lista as tarefas de um caso por `pzInsKey`.
  - `get-assignment`: lê ações disponíveis de uma tarefa (`assignmentID`).
  - `get-data-view-metadata`: lê metadados de uma data view (campos e paginação).
  - `get-skill`: lê o conteúdo de uma skill pelo nome.
  - `list-skills`: lista skills; `verbose` inclui descrições.
  - `list-available-authoring-workflows`: lista fluxos de authoring disponíveis.
  - `create-rule`: cria regra; `ruleType`, `content` e `changeRequestID` obrigatórios; `ruleSet` opcional.
  - `update-rule`: atualiza regra; `key`, `updates` e `changeRequestID` obrigatórios; controla listas por `listUpdateMode`.
  - `copy-rule`: copia regra para a branch do ChangeRequest (Save As); `sourceKey` e `changeRequestID` obrigatórios.
  - `create-case`: cria caso; `caseTypeID` obrigatório; `content` opcional.
  - `set-application-alias`: define alias de aplicação para rotear as chamadas.
  - `clear-application-alias`: remove o alias e volta ao contexto padrão.
  - `switch-application-context`: troca a aplicação por alias, rótulo ou nome validado no servidor.
  - `run-data-page`: executa data page por nome (`dataPage`, `dataPageType`); não executa activity.
  - `perform-action`: executa ação de assignment (`assignmentID`, `actionID`).
  - `trigger-optional-process`: inicia processo opcional de um caso (`caseID`, `processID`).
  - `run-pegaunits`: executa PegaUnit por `branchID`.
- **Tipos aceitos por `create-rule` (erro com `Rule-Teste-Inexistente`, 2026-11-16, sem gravar):** a lista tem os mesmos 32 tipos da lista de 2026-11-15 (ver seção 1.1). Sem diferença. (A contagem anterior, 33, estava errada: a lista tem 32 itens.)
- **Erro com tipo inexistente:** `rule type 'Rule-Teste-Inexistente' is not supported by create-rule`. A chamada não gravou nada. Tinha `changeRequestID` = `PEGAACCEL PXC-999999` (inexistente), e o tipo foi recusado antes de chegar a gravar.
- **Skills (`list-skills`, 2026-11-16):** 756 skills, mesma lista de 2026-11-15.
  - **Rule-UI-Insight:** não existe skill com esse nome. Nem tipo aceito por `create-rule`.
  - **Rule-UI-View-LandingPage:** não existe skill com esse nome. Nem tipo aceito por `create-rule`.
  - **Data Object:** `methodology-case-data-modeling` (texto: "Creating Data Objects is not supported through the agent"). Não há skill de criação de data object.
- **Comparação com a versão 0.0.12-SNAPSHOT do registro:** as 26 ferramentas e os 32 tipos aceitos são os mesmos. Não há ferramenta nova nem sumida. A única diferença é o detalhe de schema que o registro não listava (ex.: `list-skills.verbose`, `list-rules.pageSize`, descrição de `create-case` com "Returns the case ID and next assignment ID"). **Não sei** se esses detalhes mudaram ou só não estavam registrados antes.

---

## Atualização do plugin (2026-11-16)

> **Histórico (não é a referência atual):** atualização dentro do canal interno (0.0.12 → 0.0.14-SNAPSHOT). A referência atual é o plugin público 0.2.2 (seção "Plugin público 0.2.2").

Autorizada pelo mantenedor: atualizar o plugin Pega Infinity Authoring somente no Claude Code. Nenhum comando pediu aceite de licença, termos ou login.

**Antes (registrado com `installed_plugins.json` e `BUILD_INFO.txt`):**
- Versão instalada: `0.0.12-SNAPSHOT` (`installedAt` 2026-06-15T15:20:52.787Z).
- Caminho: `~/.claude/plugins/cache/Pega/pega-infinity-authoring/0.0.12-SNAPSHOT`.
- `releaseTag` do marketplace local: `0.0.11`.

**Cópias de segurança (fora do repositório versionado; valores não impressos):**
- `harness/local/`: backup local (cópia).
- Config do MCP (`~/.infinity-rules-mcp/config.json`): backup local.
- Variáveis de proxy e `JAVA_TOOL_OPTIONS`: backup local, valores não impressos. Na sessão, só `JAVA_TOOL_OPTIONS` estava definida.

**Comandos e saída:**
1. `claude plugin marketplace update Pega` → "Updating marketplace: Pega... ✔ Successfully updated marketplace: Pega" (saída 0).
2. `claude plugin update pega-infinity-authoring@Pega` → "Plugin "pega-infinity-authoring" updated from 0.0.12-SNAPSHOT to 0.0.14-SNAPSHOT for scope user. Restart to apply changes." (saída 0).

**Depois (releitura de `installed_plugins.json` e `BUILD_INFO.txt`):**
- Versão instalada: `0.0.14-SNAPSHOT`, `lastUpdated` 2026-11-16T13:03:14.601Z, `gitCommitSha` f3b271962cdb48071aab1f436a9891d97c19e8f1.
- Caminho: `.../pega-infinity-authoring/0.0.14-SNAPSHOT`.
- `releaseTag` do marketplace local: `0.0.13` (`sourceCommit` 6a5cb7cadc9fa4a9824148285bda29aff40b0c03).
- Cache: a versão `0.0.12-SNAPSHOT` continua na pasta de cache. Não a removi.
- Plugins do Copilot e do Codex: não tocados.

**Pendente:** o plugin só fica ativo depois de reiniciar o Claude Code. A comparação de ferramentas e de tipos aceitos (`create-rule`) ficou para a nova sessão. Nesta sessão não foi feita, e a seção "Verificação de 2026-11-16" continua valendo para a versão 0.0.12-SNAPSHOT.

**Correção:** o total de tipos aceitos por `create-rule` é 32, não 33 (recontagem da lista copiada do erro).

---

## Serviço pzPegaRuleAuthoringMCP (leitura, 2026-11-16, somente leitura)

> **Histórico (não é a referência atual):** leitura feita sobre o plugin do canal interno (0.0.x). Não vale para o plugin público 0.2.2 sem nova verificação.

**Serviço:** `RULE-SERVICE-MCP @BASECLASS PZPEGARULEAUTHORINGMCP #20260928T071619.757 GMT`. Rule-Service-MCP, label "Pega Rule Authoring MCP", `pyRuleSet` Pega-Comp-GenAI **01-26-09** (Final), `pyAuthenticationType` OAuth 2.0, `pyTransportType` Streamable HTTP, `pyUsage` "Used by /mcp service rest". Versão mais alta visível: **01-26-09** (é a única instância encontrada pela busca em todas as aplicações). Não sei se há outras versões não visíveis.

**1) As cinco ferramentas (`pzMCPTools`):**

| # | Ferramenta (`pyPurpose`) | Regra | Descrição lida | Parâmetros (nome, tipo, obrigatório) | Chama |
|---|---|---|---|---|---|
| 1 | `pzGetWorkflows` (label "Get workflows") | Rule-AI-Tool `RULE-AI-TOOL @BASECLASS PZGETWORKFLOWS #20260928T071619.415 GMT`, 01-26-09 | `pyIntentDescription`: "List the deterministic Pega authoring workflows available in the current application context." | nenhum de entrada | data page `D_pxFetchAvailableAuthoringWorkflows` (Rule-Declare-Pages, @baseclass, 01-26-09, `#20260928T071619.441 GMT`). Parâmetro da data page: `includeAdditionalInfo`, BOOLEAN, IN, opcional |
| 2 | `pzStartWorkflow` (label "Start workflow") | Rule-AI-Tool `RULE-AI-TOOL @BASECLASS PZSTARTWORKFLOW #20260928T071619.429 GMT`, 01-26-09 | `pyDescription`: "Used to create the case from agent". Intent: "Start a deterministic Pega authoring workflow selected from the workflow-discovery response." | `WorkflowClassID` (STRING, **obrigatório**); `StartingFieldsJSON` (STRING, opcional); `CurrentConvID` (STRING, opcional) | Activity `pzStartWorkflowAuthoring` (Rule-Obj-Activity, @baseclass, 01-26-09, `#20260928T071619.567 GMT`) |
| 3 | `pzContinueWorkflow` (label "Continue workflow") | Rule-AI-Tool `RULE-AI-TOOL @BASECLASS PZCONTINUEWORKFLOW #20260928T071619.396 GMT`, 01-26-09 | `pyDescription`: "Used to create the case from agent" (igual à da ferramenta 2). Intent: "Submit the current screen of an active deterministic Pega authoring workflow and return the next screen or completion result." | `AuthoringWorkflowSessionID` (obrigatório); `ActionID` (obrigatório); `FieldsJSON` (opcional); `CurrentConvID` (opcional) | Activity `pzContinueWorkflowAuthoring` (Rule-Obj-Activity, @baseclass, **01-26-17**, `#20261106T040832.541 GMT`; a instância 01-26-09 `#20260928T071619.502` não foi lida). Descrição da activity: "Submits values for the current fields and advances the authoring session..." |
| 4 | `pzPerformActionForWorkflow` (label "PerformActionForWorkflow") | Rule-AI-Tool `RULE-AI-TOOL @BASECLASS PZPERFORMACTIONFORWORKFLOW #20260928T071619.421 GMT`, 01-26-09 | sem `pyDescription`. Intent: "Execute an explicit edit action returned by the current deterministic authoring workflow for an already-resolved existing entity." | `AuthoringWorkflowSessionID` (obrigatório); `ActionID` (obrigatório); `fieldsJSON` (opcional); `CurrentConvID` (opcional) | Activity `pzExecuteWorkflowActionFromAgent` (Rule-Obj-Activity, @baseclass, **01-26-14**, `#20261025T173019.440 GMT`; a instância `#20260928T071619.516` não foi lida). Descrição da activity: "Executes the given local action". |
| 5 | `pzFieldValueLookup` (label "Field Value Lookup") | Rule-AI-Tool `RULE-AI-TOOL @BASECLASS PZFIELDVALUELOOKUP #20261027T164648.430 GMT`, **01-26-15** (outra versão, diferente das demais) | `pyDescription`: "This tool is designed to submit the current assignment and advance the case to the next step in its life cycle." **Esse texto não corresponde ao propósito declarado** (lookup). Intent: "Resolve a selectable value for a field on the current deterministic authoring screen." | `AssignmentContent` (obrigatório); `CurrentConvID` (opcional); `FieldName` (obrigatório); `SearchText` (opcional); `AuthoringWorkflowSessionID` (obrigatório); `FormContext` (obrigatório); `FormContextID` (obrigatório) | Activity `pzFieldValueSearchLookup` (Rule-Obj-Activity, classe `Assign-`, 01-26-09, `#20260928T071619.530 GMT`). Descrição: "Used to fetch the available options for a field" |

Observações: os "obrigatórios" são os campos `pyRequired` da lista de parâmetros da regra; não testei as chamadas. Os nomes das activities são os de `pyRuleName` do `pyIntentActionPage`. A ferramenta 1 não chama activity diretamente: chama a data page.

**Cadeia da ferramenta 1 (`pzGetWorkflows`), lida:**
- Data page `D_pxFetchAvailableAuthoringWorkflows` → LoadActivity `pxGetAvailableAuthoringWorkflows` (Rule-Obj-Activity, classe `Code-Pega-List`, 01-26-09, `#20260928T071619.486 GMT`).
- Essa activity define `pyReportName` = `pzFetchAvailableRuleAuthoringWorkflows` e `pyReportClass` = `Rule-Obj-Class`, executa o report (`pxRetrieveReportData`), e para cada classe encontrada anexa `pyDescription` (via `@getLocalizedText`), starting fields (`@pzGetStartingFieldsForCasetype`) e `pyWorkIDPrefix`/`pyRuleType`. Depois remove propriedades (`Property-Remove`).
- Report `pzFetchAvailableRuleAuthoringWorkflows` (Rule-Obj-Report-Definition, classe Rule-Obj-Class, 01-26-09, `#20260928T071619.738 GMT`): **filtro único** `.pyClassName` "StartsWith" `"Pega-Authoring-"` (AllAccess). `pyApplicationContextMode` = AppOnly; `pyFilterOnApplicationContext` = false; `pyMaxRecords` = 500; `pyPageSize` = 50. Sem privilégio listado (`pyPrivilegeList` vazio). Sem When nem toggle no caminho lido.

**2) `list-available-authoring-workflows` (2026-11-16):**
- Aplicação atual `Proc` (Processos Core): **2 itens**: `PegaAccel-AI-Work-Update-Flow` ("Flow") e `PegaAccel-AI-Work-Update-Toggle` ("Toggle").
- `core` (BRC Core, alias `core`): **os mesmos 2 itens**. Não há aplicação "BRC" separada na lista; "BRC Core" é a Core com alias `core`.
- Descrições (trechos exatos): Flow: "This class supports add / update of a flow by introducing a new shape..."; Toggle: "This class supports enabling, disabling, and updating descriptions of existing toggles within supported scopes."
- **Faltam** na lista, nas duas aplicações: "Data Object Authoring", "Insight Authoring" e "LandingPage Authoring".
- As classes desses três existem (`search-rules` com "Pega-Authoring-", Rule-Obj-Class, todas as aplicações): `Pega-Authoring-DataObject`, `Pega-Authoring-Insight`, `Pega-Authoring-LandingPage` (e as de `History-`).

**3) Como a lista é decidida (lido, não executado):**
- O filtro do report **incluiria** `Pega-Authoring-DataObject`, `Pega-Authoring-Insight` e `Pega-Authoring-LandingPage` (todos começam com "Pega-Authoring-"). Eles **não aparecem** na lista. **Não sei por quê.** Hipóteses não verificadas: restrição de contexto `AppOnly`; permissão; ou a lista da ferramenta vir de outro caminho.
- **Contradição:** `PegaAccel-AI-Work-Update-Flow` e `PegaAccel-AI-Work-Update-Toggle` **não** começam com "Pega-Authoring-", portanto o filtro lido **não** os devolveria. Logo, a lista de `list-available-authoring-workflows` **não vem só desse caminho**, ou a origem desses dois itens é outra. **Não sei qual.**
- **Fato verificado (permissão):** `run-data-page` com `D_pxFetchAvailableAuthoringWorkflows` (lista) retornou **403** "Error_No_Data_View_Access": "User does not have required permissions to access data view". O operador está no grupo `Core:Authors` (contexto `core`). Por isso não consegui ler o conteúdo da data page.
- Toggle `DataObjectInsights`: não se aplica a esta lista.

**4) Alguma das 26 ferramentas do plugin chama este serviço?**
- **Não verificado.** Nenhuma das 26 descrições (lidas via ToolSearch em 2026-11-16) cita `pzPegaRuleAuthoringMCP` nem as cinco ferramentas do serviço. `list-available-authoring-workflows` descreve "deterministic authoring workflows ... ChangeRequest pre-flight", sem citar o serviço. Não tenho evidência de que alguma delas chame o serviço.

**Troca de contexto:** para ler a lista em `core` eu troquei a aplicação com `switch-application-context` e voltei com `clear-application-alias`. `list-available-applications` confirmou `currentApplication` = `Proc` 01.01.01. Nenhuma escrita no Pega.

---

## Teste de 403 em `D_pxFetchAvailableAuthoringWorkflows` (2026-11-16)

> **Histórico (não é a referência atual):** teste feito com o plugin do canal interno (0.0.x). Não vale para o plugin público 0.2.2 sem nova verificação.

- **Correção ao pedido:** o 403 **não** ocorreu com a aplicação atual `Proc`. Nas duas tentativas anteriores o alias `core` estava ativo (a troca foi feita antes da leitura). Esta sessão repetiu a leitura nas duas aplicações.
- **Em `core` (BRC Core, grupo `Core:Authors`, alias ativo):** `run-data-page` → 403 "Error_No_Data_View_Access": "User does not have required permissions to access data view : D_pxFetchAvailableAuthoringWorkflows".
- **Em `Proc` (contexto padrão, sem alias):** 403 idêntico.
- **`list-available-authoring-workflows`:** nas duas aplicações, os mesmos 2 itens (Flow e Toggle). A lista não mudou.
- **Causa:** não determinada. Não inferida.
- **Efeito:** a data page de workflows não pode ser lida pelo operador atual nas duas aplicações. Sem ela, não há como confirmar o conteúdo que a lista usa.

---

## Permissões, access group e jar do plugin 0.0.14-SNAPSHOT (leitura, 2026-11-16, somente leitura)

> **Histórico (não é a referência atual):** jar e permissões do canal interno (0.0.14-SNAPSHOT). Não vale para o plugin público 0.2.2 sem nova verificação.

**1) Privilégios e permissões (regras lidas por `get-rule` full):**
- `D_pxFetchAvailableAuthoringWorkflows` (`RULE-DECLARE-PAGES D_PXFETCHAVAILABLEAUTHORINGWORKFLOWS #20260928T071619.441 GMT`, Pega-Comp-GenAI 01-26-09): `pyAccessGroup` vazio; `pyDataPagePrivilegesList` vazia; não há campo de "Require authentication" na leitura; privilégios exigidos: **não exposto**. A causa do 403 ("Error_No_Data_View_Access") **não sei**: a regra não lista privilégio.
- `pzPegaRuleAuthoringMCP` (`RULE-SERVICE-MCP @BASECLASS PZPEGARULEAUTHORINGMCP #20260928T071619.757 GMT`, 01-26-09): `pyAuthenticationType` = OAuth 2.0; `pyIsAuthCodeGrantType` = true; `pyIsMCPServiceEnabled` = true. Lista de privilégios ou "Require authentication": **não exposto**.
- Access group `Core:Authors` e papéis do operador: as buscas por "Core:Authors" e "Authors" (todas as aplicações) não retornaram regra de access group. **Não exposto.** Não consegui ler papéis nem privilégios do grupo. **Não sei se o operador tem esses privilégios.**
- Data page `D_pxAvailableAuthoringWorkflows` (`RULE-DECLARE-PAGES D_PXAVAILABLEAUTHORINGWORKFLOWS #20260511T165621.786 GMT`, 01-01-01): `pyAccessGroup` vazio; `pyDataPagePrivilegesList` vazia; `pyScope` thread; `pyAsync` true; `LoadActivity` `pxGetRuleAuthoringFlows`. Não lida se o operador pode acessá-la (não executada).

**2) Jar `server/infinity-rules-mcp.jar` (33,5 MB, 359 entradas):** o jar fica em `server/`, não em `resources/`. Leitura só de nomes de entradas, texto de configuração e bytes de classes (contagem de termos e strings), **sem decompilação**.
- Estrutura: `BOOT-INF/classes` (167 entradas), `BOOT-INF/lib` (69), `org/springframework` (114), `META-INF`.
- Configuração (`application.yml`): MCP por Streamable HTTP, endpoint `/mcp` (`mcp-endpoint`); OAuth com token em `/prweb/PRRestService/oauth2/v1/token` e authorize em `/prweb/PRRestService/oauth2/v1/authorize` (ambos configuráveis por variável de ambiente); caminho de skills por variável `PEGA_SKILLS_PATH`; protocolo `STREAMABLE` no modo stdio.
- **Termos pesquisados:**
  - `pzPegaRuleAuthoringMCP`: **0** ocorrências nos bytes das classes. **Não aparece.**
  - `pzStartWorkflow`: **0**. **Não aparece.**
  - `pzGetWorkflows`: **0**. **Não aparece.**
  - `workflow`: 11 ocorrências nos bytes das classes (inclui nomes como `AuthoringWorkflow.class`). Sem contexto de endpoint.
  - `authoring`: 12 ocorrências (inclui `AuthoringContext.class`). Sem contexto de endpoint.
  - `/mcp`: aparece como parte de nomes de pacote (`com/pega/mcp/...`) e no `application.yml` (`mcp-endpoint`). **Não é** endpoint do serviço Pega.
  - `streamable`: **0** nos bytes das classes; aparece em `application.yml` como `STREAMABLE` e na regra do serviço como `pyTransportType` = "Streamable HTTP".
- **Endpoints REST de Pega usados pelas classes** (`/prweb/...`): `api/application/v2/data_views/D_pxExecutePegaUnits`; `api/application/v2/casetypes`; `api/application/v2/data_views/{dataPage}/metadata`; `api/application/v2/data_views/D_pxSessionDetails`; `D_pxRuleService`; `D_pxRuleArtifacts`; `D_pxListRules`; `D_pxGetClassInstances`; `D_pxGetCaseDetails`; **`D_pxAvailableAuthoringWorkflows`**; `D_pxAIAssistantRuleSearch`; `api/application/v2/data_objects`; `api/application/v2/data/D_pxRuleService`; `api/application/v2/cases`; `api/application/v2/assignments`; `prweb/app/{}/api/...` e `prweb/api/...` (alias de aplicação).
- **Não aparece no jar:** nenhum nome das regras do serviço (`pzPegaRuleAuthoringMCP`, `pzGetWorkflows`, `pzStartWorkflow`, `pzContinueWorkflow`, `pzPerformActionForWorkflow`, `pzFieldValueLookup`); nenhum endpoint de Rule-Service-MCP; nenhuma referência a `D_pxFetchAvailableAuthoringWorkflows`. Único nome de workflow citado: `pzExecuteWorkflowForAuthoring` (2 ocorrências), que é o processo opcional citado pela ferramenta `trigger-optional-process`.
- **Conclusão (sem inferir):** o jar **não** mostra chamada ao serviço `pzPegaRuleAuthoringMCP`. Ele mostra chamada à data view **`D_pxAvailableAuthoringWorkflows`**, que é **diferente** de `D_pxFetchAvailableAuthoringWorkflows` (o nome do 403). Não sei se a lista de `list-available-authoring-workflows` vem dessa data view. Não testei: a leitura de `D_pxAvailableAuthoringWorkflows` por `run-data-page` ficou como pendência.

---

## Leitura de `D_pxAvailableAuthoringWorkflows` (2026-11-16, uma leitura autorizada)

> **Histórico (não é a referência atual):** leitura feita com o plugin do canal interno (0.0.x). Não vale para o plugin público 0.2.2 sem nova verificação.

- **Aplicação atual:** `Proc` (01.01.01), confirmada por `list-available-applications` antes da leitura. Não houve troca de aplicação.
- **Chamada:** `run-data-page` com `dataPage` = `D_pxAvailableAuthoringWorkflows`, `dataPageType` = `list`, payload com `dataViewParameters` vazio, paging 1/50 e `includeTotalCount` = true.
- **Resultado:** **sucesso** (sem 403 nem 404). Tentativa com `page`: não feita, porque `list` funcionou.
- **Resposta completa (2 registros, `pxObjClass` = Pega-API-DataExploration-Data):**
  1. `pxObjClass` Rule-Obj-Class; `pyClassName` **PegaAccel-AI-Work-Update-Flow**; `pzInsKey` RULE-OBJ-CLASS PEGAACCEL-AI-WORK-UPDATE-FLOW; `pyLabel` **Flow**; descrição: "This class supports add / update of a flow by introducing a new shape...".
  2. `pxObjClass` Rule-Obj-Class; `pyClassName` **PegaAccel-AI-Work-Update-Toggle**; `pzInsKey` RULE-OBJ-CLASS PEGAACCEL-AI-WORK-UPDATE-TOGGLE; `pyLabel` **Toggle**; descrição: "This class supports enabling, disabling, and updating descriptions of existing toggles within supported scopes...".
- **Comparação:**
  - `list-available-authoring-workflows` (Proc): mesmos 2 itens (Flow e Toggle), mesmas classes e descrições.
  - `D_pxAvailableAuthoringWorkflows` (Proc): mesmos 2 itens. **Iguais** às da lista.
  - `Pega-Authoring-DataObject`, `Pega-Authoring-Insight` e `Pega-Authoring-LandingPage`: existem como Rule-Obj-Class (busca de 2026-11-16). **Não aparecem** nem na data page nem na lista. Ou seja: estão nas classes, mas não nas duas listas, na aplicação `Proc`.
  - Flow e Toggle: aparecem nas duas listas e **não** começam com "Pega-Authoring-".
- **Diferença com a leitura de `D_pxFetchAvailableAuthoringWorkflows`:** esta data page (`D_pxAvailableAuthoringWorkflows`) deu **sucesso** em `Proc`. A outra (`D_pxFetchAvailableAuthoringWorkflows`) deu 403 em `Proc` e em `core`. A causa da diferença **não sei**: as duas regras têm `pyAccessGroup` vazio e nenhum privilégio listado.
- **Não testado:** a mesma data page em `core` (fora desta autorização). A causa de a lista não incluir as três classes `Pega-Authoring-*` **não sei**.

### Mesma leitura em `core` (BRC Core), 2026-11-16 (autorizada, uma leitura)

- **Troca declarada:** `Proc` → `core` (BRC Core, `Core:Authors`) com `switch-application-context`. `list-available-applications` confirmou `currentApplication` = Core 01.01.01.
- **Chamada:** `run-data-page`, `D_pxAvailableAuthoringWorkflows`, `list`, mesmo payload da leitura em Proc. **Sucesso** (sem 403 nem 404).
- **Resposta (2 registros, `pxObjClass` Pega-API-DataExploration-Data):**
  1. Rule-Obj-Class; `pyClassName` **PegaAccel-AI-Work-Update-Flow**; `pzInsKey` RULE-OBJ-CLASS PEGAACCEL-AI-WORK-UPDATE-FLOW; `pyLabel` Flow.
  2. Rule-Obj-Class; `pyClassName` **PegaAccel-AI-Work-Update-Toggle**; `pzInsKey` RULE-OBJ-CLASS PEGAACCEL-AI-WORK-UPDATE-TOGGLE; `pyLabel` Toggle.
- **Comparação com Proc:** a resposta é **a mesma** (mesmos 2 registros, mesmas classes e `pzInsKey`). Nada muda entre as duas aplicações nesta data page.
- **Aparecem?** `Pega-Authoring-DataObject`: **não**. `Pega-Authoring-Insight`: **não**. `Pega-Authoring-LandingPage`: **não**. Nem na data page, nem na lista, em nenhuma das duas aplicações.
- **Retorno:** `clear-application-alias` (anterior `core`) → `list-available-applications` confirmou `currentApplication` = Proc 01.01.01.
- **Causa da ausência das três classes:** não sei. Não inferida.

---

## Origem do marketplace Pega e numeração de versões (2026-11-16, somente leitura)

> **Histórico (não é a referência atual):** descreve o marketplace do canal experimental interno (SSO) e a numeração 0.0.x. A origem atual é o repositório público (seção "Plugin público 0.2.2"), verificada por `claude plugin marketplace list` com o perfil público.

**1) Origem registrada (sem tokens):**
- `claude plugin marketplace list` → `Pega`: "Source: Git (canal experimental interno da Pega, acesso por SSO)".
- `~/.claude/plugins/known_marketplaces.json` (entrada `Pega`): `source` = git; `url` = o mesmo repositório acima; `lastUpdated` 2026-11-16T13:03:05Z.
- `marketplaces/Pega/BUILD_INFO.txt`: `sourceRepository` = canal experimental interno da Pega, acesso por SSO; `releaseTag` = **0.0.13**; `sourceCommit` = 6a5cb7cadc9fa4a9824148285bda29aff40b0c03.
- `installed_plugins.json` (entrada `pega-infinity-authoring@Pega`): `version` = 0.0.14-SNAPSHOT; `gitCommitSha` = f3b271962cdb48071aab1f436a9891d97c19e8f1. **Não há campo de origem** nesta entrada.
- `plugin.json` instalado (0.0.14-SNAPSHOT): `repository` = canal experimental interno da Pega, acesso por SSO.
- **Resultado:** há **três** origens diferentes: o registro do marketplace (canal experimental interno, acesso por SSO), o `BUILD_INFO` e o `plugin.json` (o mesmo canal interno), e o repositório público citado no README (`pegasystems/infinity-ai-plugins`). **Não sei** qual delas é a fonte real da instalação.

**2) Origem é a pública `pegasystems/infinity-ai-plugins`?** Não, a registrada no marketplace não é.
- Canal experimental interno da Pega (acesso por SSO): `HEAD` sem credenciais → **302** para login SSO de empresa. **Não acessível sem autenticar.** Não autentiquei nem tentei acessar.
- Segundo canal interno (acesso por SSO): `HEAD` sem credenciais → **302** para o mesmo login SSO. **Não acessível sem autenticar.**
- `pegasystems/infinity-ai-plugins`: **200**, público.

**3) Repositório público `pegasystems/infinity-ai-plugins` (leitura sem autenticação):**
- Manifesto Claude na `main`: `plugins/pega/infinity-ai-plugins/claude/.claude-plugin/plugin.json` → `name` = `infinity-authoring`, `version` = **0.2.2**, `repository` = `https://github.com/pegasystems/infinity-ai-plugins`.
- **Diferença com o pedido:** a `main` mostra **0.2.2**, não 0.1.7. Não confirmei "0.1.7 no plugin.json da main".
- Tags (API pública, mais recente primeiro): `release-0.2.2`, `release-0.2.1`, `release-0.1.8`, `release-0.1.6`, `release-0.1.5`, `pre-release-0.1.7`. As releases 0.1.8 e 0.2.1 existem. Há também 0.2.2 (não citada no pedido).

**4) Numeração: o que explica e o que não explica (sem inferir):**
- Explica em parte: o README público diz que o plugin foi renomeado de `pega-infinity-authoring` para `infinity-authoring`. A instalação atual ainda usa o nome antigo.
- **Não explica:** a diferença de numeração. A instalação e o `BUILD_INFO` usam a linha `0.0.x` (0.0.13 e 0.0.14-SNAPSHOT), e o repositório público usa `0.1.x` e `0.2.x`. **Não sei** se a linha `0.0.x` vem do canal experimental interno ou se corresponde à `0.1.x`/`0.2.x` pública. Não há leitura que confirme a relação.
- A existência de uma tag `pre-release-0.1.7` não prova o que a `main` contém em 0.1.7: a leitura da `main` mostrou 0.2.2.

---

## Plugin público 0.2.2 (2026-11-16)

Versão confirmada pelo perfil `CLAUDE_CONFIG_DIR=$HOME/claude-profile-pega-public`: `claude plugin list` → `infinity-authoring@Pega`, versão 0.2.2, escopo user, habilitado. A versão que esta sessão carregou não foi conferida separadamente; o registro abaixo vale para o plugin desse perfil.

- **Carregamento:** ToolSearch com o prefixo `mcp__plugin_infinity-authoring_Infinity_Authoring__` (max 64) carregou **27** ferramentas.
- **Diferença com o inventário de 26:**
  - Saiu: `search-rules` e `list-available-authoring-workflows` (não carregadas).
  - Entrou: `search`, `search-skills`, `get-rule-resolve-handle`.
  - Não é possível dizer se é troca de versão ou só de carregamento.
- **Schemas lidos (ToolSearch):**
  - `create-rule`: obrigatórios `ruleType`, `content`, `branchID`, `changeDescription`; `ruleSet` opcional. **Sem `changeRequestID`.** O registro acima (seção Inventário) diz `changeRequestID` obrigatório: divergência.
  - `update-rule`: obrigatórios `key`, `updates`, `branchID`, `changeDescription`; novos `listUpdateMode` e `listUpdateModeOverrides`. **Sem `changeRequestID`.**
  - `copy-rule`: obrigatórios `sourceKey`, `branchID`; `ruleSet` opcional. **Sem `changeRequestID`.**
  - `create-case`: `caseTypeID` obrigatório, `content` opcional. A descrição diz que devolve também "the full next assignment when one is available".
  - Todas as três de escrita mandam reportar qualquer `warning` e `validationWarnings` retornado.
- **Skills (`list-skills` com `groupByParent=true`):** 66 skills-pai e soma de `childCount` = 796, total 862 pelo critério desta leitura. O registro diz 756. **Não comparável ainda:** o critério do total de 756 não foi registrado.
- **Data Object:** `methodology-case-data-modeling` diz agora "This operation must be performed directly in the Data Designer in **Infinity Studio**". O registro (6.6) cita "in App Studio". **Texto mudou.** Continua "Creating Data Objects is not supported through the agent."
- **Insight e landing page:** não há skill `Rule-UI-Insight` nem `Rule-UI-View-LandingPage`. Há "Delegating Insight Agent" (`rules-rule-ai-agent`, exemplo) e "Landing Page View" (`rules-rule-ui-view`, exemplo). Mesmo resultado do registro.
- **Não feito nesta sessão:**
  - `list-available-authoring-workflows`: não está entre as 27 ferramentas carregadas, então não foi chamada.
  - Probe de `create-rule` com tipo inexistente: não foi executado. Os parâmetros do probe anterior (`changeRequestID`) não existem mais no schema; não usar um `branchID` sem confirmação.
- **Versão:** o cache de `~/.claude` tem `0.0.12-SNAPSHOT` e `0.0.14-SNAPSHOT` (`installed_plugins.json` aponta para a 0.0.14). Esse é outro perfil, não o da sessão com o plugin 0.2.2. **Não sei** qual versão esta sessão carregou.
- **Critério de skills:** o registro acima diz 756 skills sem informar o critério. Esta leitura deu 66 skills-pai e 796 filhos (soma de `childCount`), total 862, e 829 linhas de filho com vírgula na saída salva. Não reconciliado.
- **Branch e ChangeRequest:** `methodology-change-request-workflow` não existe no catálogo. A skill que cobre branch e escrita é `methodology-rule-authoring` (ver a seção "Fluxo de branch" abaixo, desta sessão).

### Probe de tipos aceitos (sessão 3, 2026-11-16, uma chamada autorizada)

- **Chamada:** `create-rule`, `ruleType` = `Rule-Teste-Inexistente`, `content` = `{}`, `branchID` = `LOCAL002`, `changeDescription` = `probe tipos aceitos`.
- **Resultado:** erro. Não há indicação de criação. Mensagem: "rule type 'Rule-Teste-Inexistente' is not supported by create-rule. Supported types: [...]. Add schema and builder support for this rule type or use a workflow-specific authoring path."
- **Lista:** 38 tipos (contagem da lista copiada da mensagem).
- **Novos em relação aos 32 registrados (6):** `Rule-RuleSet-Version`, `Rule-Decision-DataSet`, `Rule-Application-UseCase`, `Rule-UI-Theme`, `Rule-RuleSet-Name`, `Rule-Admin-System-Settings`.
- **Sumidos (0):** nenhum dos 32 registrados saiu.
- **Continuam ausentes:** `Rule-Obj-Association`, `Rule-DataObject`, `Rule-UI-Insight`, `Rule-UI-View-LandingPage`.

### Fluxo de branch (`methodology-rule-authoring`, lido 2026-11-16)

- Toda escrita de regra é por branch. A skill diz: "Rule writes do not merge automatically into the base application ruleset."
- Selecionar branch: se houver preferência de branch, confirmar com a pessoa; se não houver, perguntar qual branch existente usar ou se deve criar uma.
- Criar ou anexar branch: `D_pxCreateBranchAndAddToTopApplication` (criar); `D_pxAddExistingBranchToTopApplication` (anexar, só com confirmação explícita).
- Validação local do `branchID` pela skill: 3 a 16 caracteres, só letras, números, `_` e `-`, primeiro caractere alfanumérico, sem prefixos `px`, `py` ou `pz`. A skill diz que a validação local não é checagem de existência nem de acesso.
- Escritas: `create-rule` e `update-rule` recebem o `branchID` selecionado; `copy-rule` recebe `branchID` e `sourceKey` (só em Save As explícito).
- Verificação: `get-rule(detail="full")` após cada escrita; `run-pegaunits` com o branch quando houver testes.
- Contexto de branch: `D_pxBranchContext` (leitura) e `D_pxUpdateBranchContext` (escrita), com `pyTaskList` e `pySummaryOfCompletedWork`.
- Revisão e merge: a skill manda deixar para o gerenciamento padrão de branch da Pega.

## Fontes oficiais

### Documentação "Developing applications with external agents"
- **URL:** https://docs.pega.com/bundle/platform/page/platform/gen-ai/building-pega-through-mcp.html
- **Data de atualização:** "2026-11-09" é relato do operador. **Não confirmada.**
- **Leitura:** **não lida.** A leitura com `ctx_fetch_and_index` retornou só o título "Pegasystems Documentation" (0,1 KB). A página provavelmente é renderizada por JavaScript. Uma tentativa anterior por WebFetch foi bloqueada por hook.
- **O que afirma:** não verificado.
- **O que NÃO cobre (por leitura):** não verificado, porque não foi lida.

### Repositório `github.com/pegasystems/infinity-ai-plugins`
- **Leitura:** lido via `ctx_fetch_and_index` (28 seções, 2026-11-16).
- **O que afirma (verificado no README indexado):**
  - Os plugins conectam ambientes de desenvolvimento ao Pega MCP.
  - Versões de Pega Infinity suportadas: 26.1+, 25.1.3+ e 24.2.5+.
  - Pré-requisitos: Node.js 22.14+ (Claude Code, Copilot CLI e Codex) e Java 17+.
  - A partir da versão 0.2.1, o lançador usa `npx` e baixa o servidor e as skills do release do GitHub.
  - O plugin foi renomeado de `pega-infinity-authoring` para `infinity-authoring`.
  - Skills citadas: `pega-setup` e `pega-assistant`.
  - Link para a documentação externa acima.
- **O que NÃO cobre (verificado por busca sem resultado):** lista de ferramentas, lista de tipos de regra aceitos por `create-rule` (busca "create-rule rule types supported" sem resultado relevante) e a API chamada. A busca por "Rule-UI-Insight" também não retornou nada.

---

## Versão do plugin

> **Histórico (não é a referência atual):** versão 0.0.12-SNAPSHOT do canal interno. A versão atual é a 0.2.2 pública (seção "Plugin público 0.2.2" e `registry.yaml`, `latest_public_verified`).

- **Instalado:** `~/.claude/plugins/cache/Pega/pega-infinity-authoring/0.0.12-SNAPSHOT/.claude-plugin/plugin.json`. Campo `version`: `0.0.12-SNAPSHOT`. Campo `name`: `pega-infinity-authoring`. Campo `repository`: canal experimental interno da Pega, acesso por SSO.
- **Divergência:** o `repository` instalado aponta para outro repositório que o README (`pegasystems/infinity-ai-plugins`). **Não sei** a relação entre os dois.
- **Versão mais recente:** **não verificada.** O README cita 0.2.1 como versão que mudou o lançador. Não li um campo de versão mais recente no repositório.
- **Comparação:** não é possível concluir se a instalada está atrás.
- **Skills (via `get-skill`, 2026-11-16):**
  - **Rule-UI-Insight:** não existe skill com esse nome. O catálogo tem "Delegating Insight Agent", que é agente, não o tipo de regra. Tipos aceitos e ferramentas: não verificado.
  - **Landing page (Rule-UI-View-LandingPage):** não existe skill com esse nome. Existe "Landing Page View" (`Rule-UI-View`, `pxViewType` landingpage, `WideNarrowPage`). Tipos aceitos: não listados. Ferramentas citadas: `get-rule`, `update-rule`, `list-rules`, `copy-rule`, `create-rule` (em `rules-rule-ui-view`).
  - **Rule-UI-View de lista:** `rules-rule-ui-view` (schema e guia, "Schema and authoring guide for Pega Constellation views (Rule-UI-View)") e "ListView (Worklist / Case Type List)" (payload `Rule-UI-View`, `pxViewType` casetypelist). Tipos aceitos: não listados na skill. Ferramentas citadas: `get-rule(detail="full")`, `list-rules`, `copy-rule`, `update-rule`, `create-rule`.
  - **Data Object:** `methodology-case-data-modeling` ("Creating Data Objects is not supported through the agent"). Ferramentas: não citadas. `rules-rule-obj-class`: "`pyClassName` is the sole identity key (from `pyKeyDefList`)". Tipos aceitos: não listados.

---

## Perguntas em aberto

1. Por que a view de lista criada pelo MCP não aparece em Other Views > List? (5.1)
2. O `RecordManager` (`Rule-UI-View-LandingPage`) pode ser alterado por `update-rule`? (1.2, 5.4)
3. Quais campos de `update-rule` são auto-derivados, e `pxViewMetadata` é um deles? (1.3, 5.2)
4. `create-rule` aceita `Rule-DataObject` ou `Rule-Obj-Association` por outro caminho? (1.1)
5. Qual formato de `content` o case type `Pega-Authoring-DataObject` aceita? (3.1, 3.2)
6. `create-case` aceita outra classe além do ChangeRequest? (3.1)
7. Por que o fluxo "Data Object Authoring" não aparece em `list-available-authoring-workflows`? Depende de permissão, versão ou aplicação? (6.1)
8. Qual é o valor da toggle `DataObjectInsights`? Relato de 403 sem permissão. (6.4)
9. `pzAddDataType` (ramo EXISTING) e seus chamadores: o que é "EXISTING" e onde é definido? (receita)
10. A versão instalada do plugin (`0.0.12-SNAPSHOT`) está atrás da mais recente? Qual é a mais recente? (versão)
11. A página "Developing applications with external agents" lista as ferramentas e os tipos de regra? Precisa de navegador ou outra leitura. (fontes)
12. A branch gravada em minúsculas (`local002`) é normal? (4.6)
13. A causa do resíduo de branch removida (KI-030) é o ruleset, o cache ou outro registro? (4.4)
14. Por que `RecordManager` tem nova aba com chave antiga? (5.4)

---

## Execução de case types

Leituras de 2026-11-16: `get-application`, `list-casetypes` (em Proc e em Core), `switch-application-context` (Proc → core → processos-core) e `clear-application-alias`. **Houve um `create-case`** (uma única chamada, autorizada pelo mantenedor para este teste), descrito em "Teste de create-case" abaixo. Houve também **uma chamada de `perform-action`** (autorizada pelo mantenedor, descrita em "Teste de perform-action" abaixo). Não foram chamados `trigger-optional-process` nem outros `create-case`.

**Aplicação atual:** Proc 01.01.01 (`Processos Core`), access group `Proc:Authors`, alias `processos-core`.

**Case types (`list-casetypes`):**

| Aplicação | Nome | Classe (`id`) | Pode criar | Origem |
|---|---|---|---|---|
| Proc | Onboarding de Cliente | `BRC-Proc-Work-OnboardingDeCliente` | sim | BRC |
| Proc | Solicitação de Crédito | `BRC-Proc-Work-SolicitacaoDeCredito` | sim | BRC |
| Proc | Emissão de Cartão | `BRC-Proc-Work-EmissaoDeCartao` | sim | BRC |
| Core | (nenhum) | — | — | `No case types found.` |

- **Processos iniciais:** a saída de `list-casetypes` não traz os processos iniciais, embora a descrição da ferramenta diga que traz. Não verificado; para ver, use `get-application` (não lista processos) ou outra leitura.
- **Produto vs. BRC:** nas duas aplicações lidas, todos os case types listados são do BRC (prefixo `BRC-`). Nenhum case type do produto (ex.: `Pega-*`) apareceu. Não sei se isso significa que o produto não tem case types nessa pilha ou que a ferramenta não os lista; não verificado.
- **Troca de contexto:** a chamada inicial usava o caminho padrão (`/prweb/api/...`, sem alias). Após a troca para `core` e o retorno, `clear-application-alias` restaurou esse caminho (`previousAlias: processos-core`). Não sei se havia alias antes desta sessão; a chamada inicial indica que não.

**Schemas (nomes e obrigatórios, conforme a definição da ferramenta nesta sessão):**

- `create-case`: obrigatório `caseTypeID` (classe completa, ex.: `MyCo-MyApp-Work-Case`). Opcional `content` (JSON, ex.: `{"processID": "pyStartCase", "parentCaseID": "WORK-1"}`).
- `get-case-assignments`: obrigatório `pzInsKey` (chave do work object, obtida de `list-cases`).
- `get-assignment`: obrigatório `assignmentID` (de `create-case` → `nextAssignmentID`).
- `perform-action`: obrigatórios `assignmentID` e `actionID`. Opcionais `content` (JSON com valores de campos) e `pageInstructions` (JSON array no formato DX, ex.: `[{"instruction":"APPEND","target":"Items","content":{"Name":"A"}}]`).
- `trigger-optional-process` (citado para referência): obrigatórios `caseID` e `processID`.

**Fluxo declarado pela ferramenta:** `create-case` → `get-assignment` → `perform-action`. Por ser escrita de estado de caso, esses três não são ferramentas de regra: o `harness/integrations/registry.yaml` os lista em `write_tools_without_changerequest`.

**Não verificado:** nenhum dos schemas acima foi executado, exceto `create-case`, `get-case-assignments` e `get-assignment` no teste abaixo; `perform-action` foi executado uma vez no teste abaixo; `trigger-optional-process` segue apenas como leitura de definição. Não sei se `create-case` aceita outra classe além do ChangeRequest (pergunta 6 acima); o teste abaixo mostra que aceitou `BRC-Proc-Work-OnboardingDeCliente` sem ChangeRequest.

### Teste de create-case (2026-11-16, escrita autorizada)

- **Autorização:** o mantenedor autorizou "sim" para uma única chamada `create-case`, sem `content`, sem retry.
- **Aplicação:** Proc 01.01.01 (confirmada por `get-application` antes da chamada).
- **Ambiente:** não verificável pelo MCP. O host e o rótulo declarados em `env.local.yaml`. Não afirmo que seja de desenvolvimento; é indício, não verificação.
- **Chamada:** `create-case` com `caseTypeID = BRC-Proc-Work-OnboardingDeCliente`, sem `content`.
- **Caso criado:** `BRC-PROC-WORK O-14001` (`businessID` `O-14001`, `createdBy` vazio, `lastUpdatedBy` `operador`).
- **Resposta (resumo literal):** `status: created`; `nextAssignmentID: ASSIGN-WORKLIST BRC-PROC-WORK O-14001!IDENTIFICAÇÃO_FLOW`; estágio `PRIM0` ("Identificação"); assignment "Informar CPF" com a ação `InformarCPF` (tipo `FlowAction`) e campo `.CPFInformado`.
- **`get-case-assignments`** (usei o `caseID` como `pzInsKey`): 1 assignment, `ASSIGN-WORKLIST BRC-PROC-WORK O-14001!IDENTIFICAÇÃO_FLOW`, `canPerform: true`, `assigneeInfo` tipo `worklist` (ID `operador`), processo `Identificação_Flow` ("Entrada de Dados").
- **`get-assignment`:** mesmo assignment; ações disponíveis: `InformarCPF`; `availableActions` do caso: `pyUpdateCaseDetails` e `pyChangeStage`.
- **Erros:** nenhum.
- **Não chamados:** `perform-action`, `trigger-optional-process`, outros `create-case`.
- **Nota para limpeza:** o caso `O-14001` continua existindo no ambiente. Não o removi, porque não há ferramenta de exclusão listada e a remoção não foi autorizada.

### Teste de perform-action (2026-11-16, escrita autorizada)

- **Autorização:** o mantenedor autorizou uma única chamada `perform-action`, neste caso.
- **Propriedade do CPF:** a ferramenta mostra o campo como `.CPFInformado` em `agentView` (tipo `TextInput`, `maxLength` 256), e como `CPFInformado` no `content` do caso (valor inicial vazio). Usei a chave do `content`, sem o ponto: `{"CPFInformado": "<CPF_DE_TESTE>"}`. O ponto não foi testado como alternativa, porque não houve retry.
- **Chamada:** `perform-action` com `assignmentID = ASSIGN-WORKLIST BRC-PROC-WORK O-14001!IDENTIFICAÇÃO_FLOW`, `actionID = InformarCPF`, o `content` acima. CPF de teste fictício, fornecido pelo mantenedor.
- **Resposta (resumo):** `status: action performed`; `confirmationNote: Thank you! The next step in this case has been routed appropriately.`; `nextAssignmentID: ASSIGN-WORKBASKET BRC-PROC-WORK O-14001!DADOSCADASTRAIS_FLOW`.
- **Estágio seguinte:** de `PRIM0` ("Identificação") para `PRIM1` ("Dados Cadastrais"). A resposta traz também `CPFInformado` com o valor enviado, e um bloco de dados de cliente que não registrei aqui.
- **`get-case-assignments` depois da ação (só leitura):** 1 assignment, `ASSIGN-WORKBASKET BRC-PROC-WORK O-14001!DADOSCADASTRAIS_FLOW`, "Dados Cadastro" (processo `DadosCadastrais_Flow`, "Registro de Dados"), atribuído à workbasket `Proc:AtendenteDeRelacionamento`, ação `RegistrarPEP` (`FlowAction`), `canPerform: true`.
- **Erros:** nenhum.
- **Não chamados:** `perform-action` de novo, `trigger-optional-process`, `create-case`.

---

## Criação de branch (caminho oficial)

Leitura somente, 2026-11-16. Troca declarada `Proc` → `core` (alias `core`, `Core:Authors`) para as leituras e retorno a `Proc` com `clear-application-alias`, confirmado por `list-available-applications`. Nenhuma escrita no Pega.

**Fonte:** o que as ferramentas retornaram. O que não foi lido está marcado "não verificado".

### 1) ChangeRequests (`get-case-details`)

- **`PEGAACCEL PXC-5`** (Open-Authoring, `pyBranchID` = `LOCAL002`, `pxApplication` = Core 01.01.01):
  - `pyStageHistory`: `Intake & Analysis` (processo `pzChangeRequestIntake_Flow`, completo, 2026-11-15 00:28:20 a 00:28:36) com dois passos: `Capture Change Request` (ASSIGNMENT63) e `Create branch` (TASK, Utility1). Depois, `Authoring` (`pzRuleAuthoring_Flow`, incompleto, início 00:28:36.396).
  - `pyStatusWork` = Open-Authoring (`pyStatusWorkTimestamp` 00:28:36.527, mesmo instante do fim do intake).
  - `pyInstructionsToPerformAssignment`: "Label must not exceed 64 characters. Branch name must be between 3 and 16 characters."
- **`PEGAACCEL PXC-3`** (Resolved-Completed, `pxApplication` = UplusFS, `pyBranchID` = `US-13001`, criado em 2026-09-17):
  - Mesmo padrão: `Intake & Analysis` com `Capture Change Request` e `Create branch` completos; `Authoring` (`pzRuleAuthoring_Flow`) e `Review` (`pzChangeReview_Flow`, aprovado); `Complete`.
  - `pyResolvedTime` = 229 min. Não há dado de quem criou a branch além de `pyOwnerUserID` = MichaelSpann.
- **Quando roda o "Create branch":** no próprio fluxo de intake, logo depois da captura do CR, antes da etapa `Authoring`. Termina antes de o status ficar Open-Authoring (ver `pyStatusWorkTimestamp`).
- **De onde vem o `pyBranchID`:** o `Create branch` lê `Primary.pyBranchID`. Esse valor é do próprio CR, preenchido na captura (`Capture Change Request`). Confirmação: o passo `Create branch` (activity `pzCreateBranchForGenAI`, ver seção 2) usa `Primary.pyBranchID`. Não verificado: a propriedade exata do formulário de captura e se o valor vem de usuário ou de regra.

### 2) Flow `pzChangeRequestIntake_Flow` (`get-rule` full)

- Chave: `RULE-OBJ-FLOW PEGAACCEL-GENAI-CHANGEREQUEST PZCHANGEREQUESTINTAKE_FLOW #20260430T111856.715 GMT`. Ruleset `Pega-Comp-GenAI` 01-01-01. `pyWorkClass` = `PegaAccel-GenAI-ChangeRequest`. `pyCanCreateWorkObject` = "false".
- Sequência: `Start1` → `ASSIGNMENT63` ("Capture Change Request", ação de transição `pyCaptureChangeRequest`, workbasket `.pyAssignAuthoring`) → `Utility1` ("Create branch", implementação **`pzCreateBranchForGenAI`**) → `END52`.
- **Não chama `D_pxCreateBranchAndAddToTopApplication`.** Chama a activity `pzCreateBranchForGenAI` (Rule-Obj-Activity, classe `PegaAccel-GenAI-ChangeRequest`, `pyRuleSetVersion` 01-01-05, instância #20260824T130633.177). Parâmetros locais: `isBranchIDExists`, `isBranchAddedToApplication`.
- **Ação que cria o CR em Open-Authoring:** não verificado diretamente. A transição do flow é `pyCaptureChangeRequest` (ASSIGNMENT63). A definição da ação não foi lida. Evidência indireta: `pyStatusWork` = Open-Authoring com timestamp logo após o fim do intake.

**Sequência de `pzCreateBranchForGenAI`** (lida nos passos):
1. Monta `TempNodePage` com `.pyLabel` = `Application.pyProductName`, `.pyProductVersion` = `Application.pyProductVersion`, `.pyBranchID` = `Primary.pyBranchID`, `.pyDescription` = `Primary.pyBranchID`, `Param.AppName`, `Param.AppVersion`, `Param.BranchId` = `Primary.pyBranchID`.
2. Precondição: `D_pxBranch[branchID: .pyBranchID].pyBranchID != ""` → define `isBranchIDExists` (ramo "já existe").
3. Se a branch não existe: chama `pzCreateBranch` (não lida).
4. Verifica se a branch já está em `Application.pyBranchList` (`@Utilities.IsInPageList`) → define `isBranchAddedToApplication`.
5. Se não está adicionada: chama `pzAddBranchToApplication` (não lida).
6. Copia mensagens de `TempNodePage` para `Primary.pyBranchID`, para mostrar na tela.
7. `Page-Remove` de `TempNodePage`.

**Pré-condição descrita no passo `pzCreateBranchAndAddToTopAppParamValidation`** (só a descrição, a activity não foi lida): "Require a branch identifier is not blank, does NOT exist, and is NOT in the App Stack already. Also validate the application exists."

**Sobre o passo `Create branch`:** a sequência acima é executada pelo flow, não por agente. Não verificado se `pzCreateBranch` cria o `Rule-RuleSet-Name` e o `Rule-RuleSet-Version` do branch, ou só o registro de branch. Para isso, ler `pzCreateBranch` e `pzAddBranchToApplication`.

### 3) Data page `D_pxCreateBranchAndAddToTopApplication` (`get-rule` full)

- Chave: `RULE-DECLARE-PAGES D_PXCREATEBRANCHANDADDTOTOPAPPLICATION #20260911T205626.796 GMT`. `pyRuleSet` Pega-Comp-GenAI 01-01-09. `pyDescription`: "Create a new branch and add it to the top Application and set it as your current branch preference". `pyStructure` = page, `pyScope` = thread, `pyRefreshStrategy` = never, `pyAllowOverride` = false, `pyIsSavable` = false.
- **Parâmetros:** `branchID` (STRING, "Branch identifier", `pyParametersParamReq` = "-1") e `Application` (STRING, opcional, "Leave blank to use the current top Application").
- **Fonte de dados:** `LoadActivity` = `pzCreateBranchAndAddToTopApplication` (classe `Pega-API-Rule`, ruleset Pega-Comp-GenAI 01-01-09).
- **Permissão:** `pyAccessGroup` vazio; `pyDataPagePrivilegesList` vazio. Privilégio da activity: `Pega-API-Rule`. `pyAuthenticatedOnly` = true na activity. Access group `Core:Authors` contém esse privilégio: não verificado.
- **Efeito declarado:** cria a branch, adiciona à aplicação de topo e define a branch como preferência atual do operador (passo `Param.BranchDevelopment` = "true" e `D_pxSetBranchDevelopmentPreferences`). Esse último efeito muda a preferência do operador.
- **Ação de escrita:** sim, pelo nome e pelo efeito declarado. A activity `pzCreateBranchAndAddToTopApplication` (ver abaixo) chama `pzCreateBranch`, `pzAddBranchToApplication` e `D_pxSetBranchDevelopmentPreferences`.
- **Activity `pzCreateBranchAndAddToTopApplication`** (classe `Pega-API-Rule`, Pega-Comp-GenAI 01-01-09, #20260911T205626.819): passos em ordem: validação de parâmetros; `Page-New` de `TempNodePage`; set de `.pyLabel`, `.pyProductVersion`, `.pyBranchID` = `Param.branchID`; chamada a `pzCreateBranch` (se a branch não existe); `pzAddBranchToApplication` (se não está adicionada); `Page-Set-Messages`; `D_pxSetBranchDevelopmentPreferences` com `Param.Branch` e `Param.BranchDevelopment` = "true"; `pzCopyFreshSessionInformationToThePrimaryPage`; `Page-Remove`.
- **Chamada pelo agente:** o `run-data-page` existe (tipo `page`, payload plano). **Não verificado** se executa o `LoadActivity` com efeito de escrita em modo `page`. Como a leitura é fonte de dado e a ação cria branch e troca preferência, a chamada depende de "sim" explícito por caso.
- **Diferença com a escrita pelo flow:** o flow usa a activity `pzCreateBranchForGenAI`, não a data page. A data page é a rota do operador (Branch Management / "criar e definir preferência").

### 4) Skill `rules-rule-ruleset-branch` (`get-skill`, lida inteira)

- Frontmatter: `name: Rule-RuleSet-Branch` ("Schema and reference guide for Pega branch rules").
- **Criação:** "These are **reference examples** ... They are not create payloads — agents never create `Rule-RuleSet-Branch` records." E: "Branch records are created or attached explicitly through the branch data-page APIs workflow, Dev Studio wizard, Branch Management API)." O texto da skill está assim, com um parêntese sem abertura. Interpretação ("data-page APIs workflow") não confirmada.
- **Identidade:** "`pyBranchID` is the sole identity key (from `pyKeyDefList`)." "`pyRuleName` is set by the platform on save (lowercase branch name) and can be omitted." "Infrastructure rule type."
- **Exemplos:** `stub` → `{"pyBranchID": "MyBranch"}`. `labeled-branch` → `{"pyBranchID": "UpdateProcess", "pyLabel": "Update the business process to have more features"}`.
- **Seleção:** a skill não trata seleção de branch. Não verificado nela. A seleção está em `methodology-rule-authoring` ("Select a branch"): confirmar com o usuário se há preferência; se não há, perguntar qual branch usar ou se deve criar uma.
- **Remoção:** a skill não trata remoção. Não verificado.

### 5) Namespaces lidos

- `search` por `LOCAL001`: retorna `RULE-RULESET-BRANCH LOCAL001` (o registro de branch ainda existe). `LOCAL002`: retorna `RULE-RULESET-BRANCH LOCAL002`, `RULE-RULESET-NAME CORE_BRANCH_LOCAL002` e `RULE-RULESET-VERSION CORE_BRANCH_LOCAL002 01-01-01`. `LOCAL003`: nenhum resultado.
- `list-casetypes` na Core: "No case types found". `get-application` da Core: sem CaseTypes.
- Classe `PegaAccel-GenAI-ChangeRequest` (`get-rule` full, ruleset Pega-Comp-GenAI): `pyHasInstances` = "false", `pyClassType` = Concrete, `pyDerivesFrom` = `Work-Cover-`. Não verificado se o campo contradiz os CRs existentes.

### 6) Consequências para o harness

- O agente **não** deve usar `create-rule` com `Rule-RuleSet-Branch`. A skill proíbe, e a descrição de `create-rule` exige branch existente.
- **Caminho decidido pelo mantenedor (2026-11-16):** a branch nasce do intake do CR. O agente cria o CR por `create-case` e informa o `pyBranchID` por `perform-action` no assignment "Capture Change Request", com o "sim" explícito por caso. A data page `D_pxCreateBranchAndAddToTopApplication` **não** é usada, porque muda a preferência de branch do operador (KI-029).
- O E9 passa a ser: "criar o CR por `create-case`, informar o `pyBranchID` por `perform-action` no assignment de captura, e confirmar se a branch nasce com esse ID". Ver a subseção abaixo sobre a preferência de branch.

### 7) Teste de `create-case` (PEGAACCEL PXC-6, 2026-11-16, escrita autorizada uma vez)

- **Autorização:** uma chamada `create-case`, contexto Core declarado, `caseTypeID` = `PegaAccel-GenAI-ChangeRequest`, sem `content`, sem retry.
- **Chamada:** `create-case` com `caseTypeID` = `PegaAccel-GenAI-ChangeRequest`. Resultado: `status: created`, `caseID: PEGAACCEL PXC-6`, `nextAssignmentID: ASSIGN-WORKBASKET PEGAACCEL PXC-6!PZCHANGEREQUESTINTAKE_FLOW`. Erros: nenhum.
- **Estado inicial do CR:** `status: New`, `stageLabel: Intake & Analysis`, `pyViewName: pyCaptureChangeRequest`. **Não está em Open-Authoring**: o status Open-Authoring só aparece depois do passo de captura, conforme a leitura de PXC-5.
- **Campo `pyBranchID` no nascimento: `LOCAL002`**, preenchido sem ninguém informar. Veio da preferência de branch do operador (`pyIsBranchDevToggleON` = true). Não é o ID que a história exige.
- **`get-assignment` do passo "Capture Change Request" (só leitura):**
  - Ação: `pyCaptureChangeRequest` (FlowAction).
  - Campos (7): `.pyInstructionsToPerformAssignment` (somente leitura, texto de regra de tamanho), `.pyBranchSelectInstructions` (somente leitura, diz que a branch `LOCAL002` "will always take precedence and will be selected for all operations, regardless of any other branch ID specified"), `.pyLabel` (obrigatório, máximo 64, padrão "Change Request"), `.pyChangeDescription` (obrigatório), `.pyIsBranchDevToggleON` (somente leitura, true), `.pyBranchID` (obrigatório, validado como `BranchName`, máximo 3 a 16, valor atual `LOCAL002`), `.pyToDos` (obrigatório).
  - Onde entra o `pyBranchID`: campo `.pyBranchID` deste assignment. **Mas a preferência de branch sobrepõe o valor informado**, segundo o próprio texto da tela.
- **Consequência para o E9:** antes de informar um ID diferente de `LOCAL002`, é preciso que a preferência de branch do operador esteja desativada (no App Studio, `pyBranchDevToggle`), ou que o flow respeite o ID informado. Nenhum dos dois foi testado. Não desativei a preferência, porque isso muda estado do operador e não foi autorizado.
- **Não chamados:** `perform-action`, `trigger-optional-process`, `create-case` de novo. O CR `PXC-6` fica aberto em `New`, sem branch criada por ele.
- **Nota de limpeza:** o `PXC-6` existe no ambiente. Não há ferramenta para cancelá-lo; fica para você (UI).

### 8) Verificação antes do `perform-action` com LOCAL003 (2026-11-16, somente leitura)

- **Preferência do operador na Core, antes:** `get-application` e `list-available-applications` (contexto Core) mostravam `pyBranch` = LOCAL002 e `pyBranchDevToggle` = true na sessão de criação do PXC-6.
- **Preferência do operador na Core, agora (≈16:17):** `pyApplication` = "", `pyBranch` = "", `pyBranchDevToggle` = false. A preferência foi **limpa** entre a criação e esta leitura. Não sei quem alterou nem quando. Não alterei nada.
- **Estado do PXC-6 (`get-case-details`, ≈16:17):** `pyStatusWork` = New, `pyBranchID` = LOCAL002, `pyIsBranchDevToggleON` = true, `pyBranchSelectInstructionsForReview` = "Branch Selected: LOCAL002. This branch was selected based on your operator branch preferences." O CR **manteve** o LOCAL002 herdado da preferência do momento da criação, mesmo com a preferência já limpa.
- **Assignment `ASSIGN-WORKBASKET PEGAACCEL PXC-6!PZCHANGEREQUESTINTAKE_FLOW` (`get-assignment`):** o campo `.pyBranchID` continua com `data: LOCAL002`. Tipo TextInput, obrigatório, `validateAs: BranchName`. `.pyToDos` é TextArea obrigatório, com valor vazio. Ação `pyCaptureChangeRequest`.
- **Regra observada (a confirmar antes de virar regra do harness):** a preferência de branch do operador é **copiada para o CR na criação** (`pyBranchID` e `pyIsBranchDevToggleON`). Limpar a preferência depois não altera o CR já criado.
- **`perform-action`:** **não chamado.** A pré-condição do mantenedor (preferência ainda LOCAL002 → parar) não se aplicou, porque a preferência já estava limpa. O bloqueio agora é o campo `pyToDos`: obrigatório, TextArea, sem valor definido na autorização. Pedido do mantenedor: informar o texto de `pyToDos` antes de executar.

### 9) `perform-action` no "Capture Change Request" com LOCAL003 (PEGAACCEL PXC-6, 2026-11-16, escrita autorizada uma vez)

- **Pré-condição:** preferência do operador na Core ainda limpa (`pyBranch` vazio, `pyBranchDevToggle` false), confirmada por `list-available-applications` no contexto Core antes da chamada.
- **Chamada:** `perform-action`, `assignmentID` = `ASSIGN-WORKBASKET PEGAACCEL PXC-6!PZCHANGEREQUESTINTAKE_FLOW`, `actionID` = `pyCaptureChangeRequest`, `content` com `pyLabel` = "Data objects País, Estado e Cidade", `pyChangeDescription` = "Criar os data objects País, Estado e Cidade na aplicação BRC Core", `pyBranchID` = `LOCAL003`, `pyToDos` com os cinco itens autorizados.
- **Resultado:** `status: action performed`, `confirmationNote: Thank you for your input.`, `nextAssignmentID: ASSIGN-WORKBASKET PEGAACCEL PXC-6!PZRULEAUTHORING_FLOW` (passo "Author Rule", ação `pyAuthorRuleChanges`). Erros: nenhum. Sem retry.
- **Estado do CR depois (`get-case-details`):**
  - `pyStatusWork` = Open-Authoring (`pyStatusWorkTimestamp` 16:19:19.342), `pyStatusWorkOld` = Open-Authoring.
  - Estágio: `Authoring` (PRIM1). `pxStageHistory`: `Intake & Analysis` completo (`pzChangeRequestIntake_Flow`, passos `Capture Change Request` e `Create branch`, ambos com `pxCompletedTime` 16:19:19.313) e `Authoring` (`pzRuleAuthoring_Flow`, em andamento).
  - `pyBranchID` = **LOCAL003**. `pyLabel` = "Data objects País, Estado e Cidade", `pyChangeDescription` = "Criar os data objects País, Estado e Cidade na aplicação BRC Core", `pyToDos` com os cinco itens.
  - Resíduo: `pyBranchSelectInstructionsForReview` ainda diz "Branch Selected: LOCAL002 ... based on your operator branch preferences". Esse texto foi gerado na criação e não foi atualizado pela ação. Não é usado como fonte de branch, mas é uma inconsistência de tela a registrar.
- **Branches da Core (`list-available-applications`, contexto Core):** `pyBranchList` = `LOCAL003` e `LOCAL002`. Ou seja, `LOCAL003` foi anexada à aplicação Core.
- **Ruleset `CORE_BRANCH_LOCAL003`:** **não existe**. `get-rule` `RULE-RULESET-NAME CORE_BRANCH_LOCAL003` retornou 500, `pzErrorRuleNotFound`. A busca por `LOCAL003` (todas as aplicações) retornou só `RULE-RULESET-BRANCH LOCAL003` (`get-rule` retornou só `ruleSet: local003`).
- **Consequência observada:** o intake registrou a branch (`Rule-RuleSet-Branch` e anexação à Core), mas **não** criou o `Rule-RuleSet-Name` `CORE_BRANCH_LOCAL003`. Se o `Core_Branch_LOCAL002` existe e o `LOCAL003` não tem ruleset, a escrita de regras na branch LOCAL003 ainda não tem ruleset de destino. **Resolvido (seção 13):** o ruleset nasce na primeira escrita de regra.
- **Preferência do operador depois da ação:** continua limpa (`pyBranch` vazio, `pyBranchDevToggle` false). A ação não ativou preferência.
- **Não chamados:** nenhuma seleção de branch, nenhuma alteração de preferência, nenhum `perform-action` novo, nenhum `create-rule`.
- **Nota de limpeza:** o PXC-6 e a branch LOCAL003 existem no ambiente. Remoção fica com você (UI).

### 10) Origem do ruleset `CORE_BRANCH_LOCAL002` (leitura, 2026-11-16)

Pergunta: o ruleset nasceu no intake do CR, na primeira gravação de regra, ou por outra via? Leitura só com `get-rule` (`detail` full). Os campos de criação não vieram nos registros de ruleset e de branch. Onde não há dado, está marcado.

**Dados lidos:**

| Registro | Campos de criação | Campos de atualização | Observação |
|---|---|---|---|
| `RULE-RULESET-NAME CORE_BRANCH_LOCAL002` | `pxCreateDateTime` e `pxCreateOperator` **não retornados** | `pxUpdateOperator` = operador. Não há `pxUpdateDateTime` | `pyBaseRule` = true, `pyRuleSetType` = BRANCH, `pyBranchID` = LOCAL002, `pyTotalRulesGrandCount` = 7. Um aviso do próprio ruleset ("Rule Base is Checked") tem `pxWarningCreatedTime` = **2026-11-15T00:34:29.769Z**, criado por operador. |
| `RULE-RULESET-VERSION CORE_BRANCH_LOCAL002 01-01-01` | **não retornados** | `pxUpdateOperator` = operador | `pyRuleSetVersionEffectiveDate` = **2026-11-15** (só a data, sem hora). `pyVersionSecure` = false. |
| `RULE-RULESET-BRANCH LOCAL002` | **não retornados** | `pxUpdateOperator` = operador | `pyBranchID` = local002 (minúsculas). |
| `RULE-RULESET-BRANCH LOCAL003` (recém-criado) | **não retornados** | `pxUpdateOperator` = operador | `pyBranchID` = local003. **Não há `RULE-RULESET-NAME` nem `RULE-RULESET-VERSION` para LOCAL003** (`get-rule` retornou 500, "Rule not found", na leitura anterior). |
| Primeira regra vista em LOCAL002: `RULE-OBJ-CLASS BRC-CORE-DATA-PAIS` | classe sem `pxCreateDateTime` no nível da regra | `pxUpdateOperator` = operador | `pyRuleSet` = `Core_Branch_LOCAL002`. O registro de propriedade `pyGUID` embutido na classe tem `pxCreateDateTime` = **2026-11-15T00:38:27.486Z**, criado por operador. Esse é o registro mais antigo de regra em LOCAL002 que apareceu. Não é prova de que a classe nasceu nesse instante. |

**Referências de tempo (já registradas):**
- Intake do PXC-5: `Capture Change Request` e `Create branch` completos em **2026-11-15 00:28:36.316** (fim do intake; início do Authoring em 00:28:36.396).
- Aviso de ruleset de LOCAL002: **00:34:29.769**, ou seja, o ruleset já existia nesse instante.
- Propriedade `pyGUID` da classe: **00:38:27.486**.

**Conclusão (só o que foi lido):**
- Verificado: o ruleset `Core_Branch_LOCAL002` existia até 00:34:29 de 2026-11-15, depois do fim do intake (00:28:36).
- **Não verificado:** se ele nasceu **no intake** (entre 00:28:36 e 00:34:29) ou **na primeira gravação** de regra. Os registros não trazem `pxCreateDateTime` do ruleset nem da versão, então não há como distinguir.
- Dado relevante, mas não conclusivo: no PXC-6, o mesmo intake (`Create branch` concluído em 16:19:19.313) **não criou** o `Rule-RuleSet-Name` de LOCAL003. Cinco minutos depois, o ruleset não existia. Isso mostra que o intake registra a branch e a anexa à aplicação, mas não garante o ruleset. Não prova a origem de LOCAL002.
- Não verificado: a via que criou o ruleset de LOCAL002 (primeiro `create-rule` com `branchID`, ou outra rotina do Pega).

**Como fechar a pergunta (sem escrita):** ler o histórico de `Core_Branch_LOCAL002` e de `Core_Branch_LOCAL003` pela UI (Records / History), ou pedir ao mantenedor o log do App Studio. Não há ferramenta de leitura de histórico de ruleset no MCP.

### 11) Limpeza pela UI e Parte 1 antes do `create-rule` (2026-11-16, só leitura, contexto Core)

Você informou que LOCAL002 e `CORE_BRANCH_LOCAL002` foram apagados pela UI. Conferi os itens (a), (b) e (c). **Divergência em (a): parei e não executei a Parte 2 (`create-rule`).**

- **(a) LOCAL002: divergência.**
  - `RULE-RULESET-NAME CORE_BRANCH_LOCAL002`: não existe (500, "pzErrorRuleNotFound"). **OK.**
  - `RULE-RULESET-VERSION CORE_BRANCH_LOCAL002 01-01-01`: não existe (500). **OK.**
  - `list-available-applications` (contexto Core): `pyBranchList` = **só LOCAL003**. LOCAL002 saiu da lista. **OK.**
  - `RULE-RULESET-BRANCH LOCAL002`: **ainda existe** (`get-rule` full retornou `pyBranchID` = local002, `pyLabel` = LOCAL002, `pxUpdateOperator` = operador). A busca por `LOCAL002` (todas as aplicações) também a retorna, como único resultado. **Divergência:** você disse que o registro de branch sumiu.
- **(b) Classes e ruleset:** `RULE-OBJ-CLASS BRC-CORE-DATA-PAIS`, `-ESTADO` e `-CIDADE`: não existem (500, "pzErrorRuleNotFound"). **OK.** `RULE-RULESET-NAME CORE_BRANCH_LOCAL003`: não existe (500). **OK.**
- **(c) PXC-6:** `pyStatusWork` = Open-Authoring, `pyStage` = Authoring (PRIM1), `pyBranchID` = **LOCAL003**. **OK.** Resíduo: `pyBranchSelectInstructionsForReview` ainda diz "Branch Selected: LOCAL002".

**Estado após a leitura:**
- Preferência do operador na Core: limpa (`pyBranch` vazio, `pyBranchDevToggle` false).
- Não houve escrita no Pega, nem `create-rule`.
- Voltei para Proc, confirmado por `list-available-applications`.

**Pendente (sua decisão):** o registro `RULE-RULESET-BRANCH LOCAL002` ainda existe. Confirme se ele deve ser apagado pela UI ou se a remoção do registro não é esperada, antes de eu executar a Parte 2. A Parte 2 só roda com (a) limpo.

**Resíduo conhecido aceito (2026-11-16):** `RULE-RULESET-BRANCH LOCAL002` continua existindo como registro solto, sem ruleset e sem vínculo com a Core. Mesmo caso da `LOCAL001`. Aceito pelo mantenedor. Não apagar nem alterar.

### 12) Parte 2 (`create-rule` da classe País): **não executada**, parada no gate do playbook (2026-11-16)

- **Pré-leitura obrigatória pelo `methodology-rule-authoring`:** `rules-rule-obj-class` e o exemplo `stub` lidos. O stub tem `pyClassName`, `pyLabel`, `pyDescription`, `pyDerivesFrom` (`Work-Cover-` no exemplo) e `pyUsage`, sem `pyKeyDefList`. O payload do playbook é compatível com esse stub.
- **Divergência de orientação (não do payload):** a skill `rules-rule-obj-class` recomenda definir `pyKeyDefList` no primeiro `create-rule`, porque a chave fica travada depois da provisão da tabela. O playbook decidiu o contrário (classe sem `pyKeyDefList`, chave `pyGUID`, a partir do aprendizado de `BRC-Core-Data-Pais`). Você mandou seguir o playbook. Registro a divergência; não é bloqueio do payload.
- **Gate de ruleset base (playbook, "Portão antes de qualquer passo manual ou authoring"):** leitura de `pyVersionSecure` (`get-rule` full):
  - `RULE-RULESET-VERSION CORE 01-01-01`: `pyVersionSecure` = **false** (aberta).
  - `RULE-RULESET-VERSION CORE 01-01-02`: `pyVersionSecure` = **false** (aberta).
  - `RULE-RULESET-VERSION BRC 01-01-01`: `pyVersionSecure` = **false** (aberta).
  - O playbook diz que, com alguma versão aberta, o agente avisa e para. Só segue com autorização explícita da pessoa, com o texto da versão, registrada no `status.md` da mudança. Sua autorização desta rodada é para uma escrita em `LOCAL003`, não cita versão de base e não está no `status.md`. Por isso parei.
- **Não executado:** nenhum `create-rule`, nenhuma escrita. Nenhum retry.
- **Pergunta ao mantenedor:** (a) você confirma que a escrita em `LOCAL003` atende ao gate, sem autorização de base; ou (b) autoriza explicitamente, com o texto "autorizo escrever na base aberta Core 01-01-01 para esta mudança" (ou a versão que for), e isso é registrado no `status.md`.
- **Pós-escrita (não feita):** ruleset em que a regra caiu, `CORE_BRANCH_LOCAL003` (Name e Version, datas) e efeito em rulesets base.

### 13) Tentativa de `create-rule` da classe País em LOCAL003 (2026-11-16, escrita autorizada uma vez): **erro**, sem retry

- **Decisão do mantenedor:** escrita em LOCAL003 atende ao gate. Nenhuma escrita em versão de ruleset base (Core 01-01-01, Core 01-01-02, BRC 01-01-01). Tudo na branch.
- **Contexto:** troca declarada `Proc` → `core` (alias `core`) antes da chamada, porque o CR PXC-6 é da aplicação Core (AGENTS.md: escrever na aplicação do CR). Retorno a Proc depois, confirmado por `list-available-applications`.
- **Descrição e schema lidos antes da chamada (`create-rule`):**
  - `branchID`: "The branch identifier, 3-16 characters using letters, numbers, underscores, or hyphens." LOCAL003 atende.
  - Descrição: "Requires an existing branch ruleset — provide its branchID so the rule is written to the branch rather than the base ruleset."
  - `ruleSet` (opcional): "If left blank, the branch ruleset will default to the ruleset associated to the applies-to class of the rule. If the rule has no applies to class, it will choose the ruleset associated with your Application." Deixei em branco, como o playbook não define ruleSet.
  - **O que acontece se o ruleset da branch não existir:** a descrição não diz. **Não verificado** pelo texto; o resultado observado está abaixo.
- **Chamada:** `create-rule`, `ruleType` = `Rule-Obj-Class`, `branchID` = `LOCAL003`, `changeDescription` = "Classe País (BRC-Core-Data-Pais) sem pyKeyDefList, ChangeRequest PXC-6, branch LOCAL003", `content` = `{"pxObjClass": "Rule-Obj-Class", "pyClassName": "BRC-Core-Data-Pais", "pyLabel": "País", "pyDerivesFrom": "BRC-Core-Data", "pyCreateDedicatedTable": "true", "pyDescription": "Data object de países. Sem pyKeyDefList: a chave é gerada na adoção (pyGUID).", "pyUsage": "Data object de países"}`. Sem `pyKeyDefList`.
- **Erro exato:** `Error creating rule: 500 Internal Server Error: "{"errorClassification":"Execution error","localizedValue":"Execution error.","errorDetails":[{"message":"pyExecutionError\tRule creation failed Create new record failed: .pyClassGroupIndicator:  Selection of Class Group Indicator is Required.", ... "localizedValue":"Implementation resulted in an exception"}]}"`
  - Causa indicada pelo erro: falta `pyClassGroupIndicator` no payload. O playbook não define esse campo; o stub do `rules-rule-obj-class` também não o tem. Não corrigi, porque a classe de dados da Core usa `NOCLASSGROUP` (lido em `BRC-Core-Data-Pais` antes) e esse valor não está no playbook. **Pergunta ao mantenedor:** confirmar `pyClassGroupIndicator` = `NOCLASSGROUP` para repetir.
- **Sem retry.** Nenhuma outra escrita.
- **Leitura depois do erro (só leitura):**
  - `RULE-OBJ-CLASS BRC-CORE-DATA-PAIS`: **não existe** (`pzErrorRuleNotFound`). A classe não foi criada.
  - `RULE-RULESET-NAME CORE_BRANCH_LOCAL003` (full): **existe agora**. `pyBranchID` = LOCAL003, `pyBranchOrigin` = Core, `pyRuleSetType` = BRANCH, `pyBranchRuleSet` implícito, `pyBaseRule` = true (como nos outros rulesets de branch), `pyUseCheckOut` = true. `pxWarningCreatedTime` = **2026-11-16T16:28:38.505Z** (operador), warning "Rule Base is Checked".
  - `RULE-RULESET-VERSION CORE_BRANCH_LOCAL003 01-01-01` (full): existe. `pyRuleSetVersionEffectiveDate` = **2026-11-16**, `pyVersionSecure` = false, `pyRuleAvailable` = Yes, `pyBranchID` = LOCAL003, `pyBranchOrigin` = Core. Sem timestamp de criação do registro (campo não retornado).
  - **Em 16:25 (leitura anterior), o ruleset não existia.** Entre 16:25 e 16:28:38 apareceu. O único evento de escrita no intervalo foi esta chamada `create-rule`, que falhou na validação da classe.
  - **Conclusão observada:** a chamada de `create-rule` em LOCAL003 criou o ruleset `CORE_BRANCH_LOCAL003` e a versão `01-01-01` antes de falhar na validação da classe. A criação de ruleset acontece na primeira escrita, não no intake (confirma o indício da seção 10 para LOCAL003). Não é prova da origem de LOCAL002.
  - Ruleset base: **não verificado** se recebeu algo. A leitura de `pyVersionSecure` dos base não mudou (não reli depois); nenhum sinal de escrita nos base foi lido, mas não há leitura de histórico.
- **Estado final:** Proc (confirmado). Classe País não existe. Ruleset e versão de LOCAL003 existem. Preferência limpa.
- **Limpeza pela UI (se necessário):** o ruleset `CORE_BRANCH_LOCAL003` e a versão foram criados pela tentativa. Não apaguei.
- **Correção de registro (2026-11-16):** o ruleset da branch nasce na **primeira escrita de regra**, verificado em LOCAL003 (16:28:38), mesmo com a chamada `create-rule` falhando. O intake não o cria. A origem do ruleset de `LOCAL002` segue **não verificada** (seção 10).

### 14) Segunda tentativa de `create-rule` da classe País, com `pyClassGroupIndicator` = NOCLASSGROUP (2026-11-16): **criada em LOCAL003**

- **Pré-leitura (só leitura):** `pyClassGroupIndicator` = `NOCLASSGROUP` em duas classes de dados de produto da Core, ambas com `pyCreateDedicatedTable` = true: `RULE-OBJ-CLASS BRC-CORE-DATA-ACCOUNT` e `RULE-OBJ-CLASS BRC-CORE-DATA-CARD` (`get-rule` full, ruleSet `Core`). A receita do agente interno não define o valor. Nenhuma divergência; prossegui.
- **Chamada:** `create-rule`, `ruleType` = `Rule-Obj-Class`, `branchID` = `LOCAL003`, `changeDescription` = "Classe País (BRC-Core-Data-Pais) sem pyKeyDefList, ChangeRequest PXC-6, branch LOCAL003", `content` = payload da seção 13 mais `"pyClassGroupIndicator": "NOCLASSGROUP"`. Sem retry.
- **Resultado:** `status: created`. `responseData`: `pyRuleInsKey` = `RULE-OBJ-CLASS BRC-CORE-DATA-PAIS`. `autoDerived`: `pyRuleSetVersion` = `01-01-01`, `pyInitialVersion` = `01-01-01`. `autoFilled`: `pyClassType` = Concrete.
- **Leitura depois (`get-rule` full e `list-rules` com `visibility` = branch-only e `branchID` = LOCAL003):**
  - `pyRuleSet` = **`Core_Branch_LOCAL003`**. `pyRuleSetVersion` vazio (o ruleset está na versão `01-01-01` da branch, conforme `autoDerived`).
  - `pyClassGroupIndicator` = NOCLASSGROUP. `pyClassGroup` = `BRC-Core-Data-Pais` (automático). `pyCreateDedicatedTable` = true. `pyKeyDefList` contém só o item vazio `Embed-ClassKeys` (sem chave; coerente com "sem pyKeyDefList").
  - **`list-rules` (branch-only LOCAL003, Rule-Obj-Class)** retornou 2 regras, ambas com `ruleSet` = `Core_Branch_LOCAL003`: `País` (`BRC-Core-Data-Pais`) e `History-BRC-Core-Data-Pais`. A History- foi criada automaticamente junto com a classe, como nas tentativas de LOCAL001 (KI-030). Não foi criada por nós diretamente.
  - Ruleset `RULE-RULESET-VERSION CORE_BRANCH_LOCAL003 01-01-01`: `pyVersionSecure` = false, `pyBranchOrigin` = Core, `pyRuleSetVersionEffectiveDate` = 2026-11-16.
- **Efeito em ruleset base:**
  - **Verificado:** a regra e a History- estão só em `Core_Branch_LOCAL003` (nenhum ruleset base aparece na listagem da branch).
  - **Não verificado:** se `Core 01-01-01`, `Core 01-01-02` ou `BRC 01-01-01` receberam regra nova ou alterada desde 16:28. Não há ferramenta de listagem por ruleset nem por data, e `list-rules` não filtra por ruleset base.
  - **Não verificado:** a entrada de Localization (`RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS`) em `Core` base. A leitura retornou "pzErrorRuleNotFound" no contexto Core, então não há comparação com `20261113T201721.609 GMT`. Chave a confirmar (o playbook pode ter outra forma de chave).
- **Estado final:** Proc (confirmado). Preferência de branch da Core: não foi relida nesta rodada (verificada limpa antes do create-rule no contexto Core de 2026-11-16).
- **Limpeza:** `History-BRC-Core-Data-Pais` e `BRC-Core-Data-Pais` ficam em `Core_Branch_LOCAL003`. Remoção pela UI, se necessário; não apaguei.

### 15) `create-rule` da classe Estado em LOCAL003 (2026-11-16): **criada**; roteiro do marco 1 entregue

- **Autorização:** UMA chamada, `BRC-Core-Data-Estado`, branchID LOCAL003, mesmo padrão da País (`pyClassGroupIndicator` = NOCLASSGROUP). Contexto Core declarado.
- **Resultado:** `status: created`, `pyRuleInsKey` = `RULE-OBJ-CLASS BRC-CORE-DATA-ESTADO`, `pyRuleSetVersion` = 01-01-01. Sem erro.
- **Leitura depois:** `get-rule` full: `pyRuleSet` = **`Core_Branch_LOCAL003`**, `pyClassGroupIndicator` = NOCLASSGROUP, `pyCreateDedicatedTable` = true, `pyKeyDefList` vazio (`Embed-ClassKeys`). `list-rules` (branch-only LOCAL003): 4 regras, todas em `Core_Branch_LOCAL003`: `History-BRC-Core-Data-Pais` e `History-BRC-Core-Data-Estado` (criadas automaticamente), `País` e `Estado`.
- **Base:** nenhuma regra fora de `Core_Branch_LOCAL003` na listagem da branch. Checagem de base por busca após a primeira propriedade (decisão do mantenedor). A chave de Localization não foi adivinhada; lacuna registrada como limitação.
- **Mantido:** `History-BRC-Core-Data-Pais` e `History-BRC-Core-Data-Estado` em `Core_Branch_LOCAL003` (decisão do mantenedor).
- **Limitação:** não há ferramenta para checar o ruleset base por data ou por listagem. A verificação de base depende da busca por nome, depois de cada escrita de propriedade.

**Roteiro do marco 1 (entregue; não executado):**

*(a) Passos por MCP (cada um com "sim" por caso):*
1. Classes País e Estado: **feitas** (LOCAL003).
2. Depois da adoção de País e Estado pela UI (passo b): ler as regras geradas (`get-rule`, passo 5 do playbook). Sem "sim" (leitura).
3. Propriedades e class metadata de País e Estado: `Rule-Obj-Property` e `Rule-ClassMetadata` (playbook, passo 2). **Não estão no plano do status.md**: o plano lista só as classes. **Preciso de decisão:** quais propriedades de País e Estado entram no marco 1. Sim por caso, depois da adoção.
4. Checagem de base por busca após a primeira propriedade (decisão do mantenedor).

*(b) Passos na UI, na ordem (com o gate de branch):*
- **Gate antes de qualquer passo manual:** selecionar a branch **LOCAL003** no seletor de branch do App Studio e confirmar o cabeçalho `Core [Branch: LOCAL003]`, com print ou texto ao agente. **Fonte:** playbook, "PORTÃO: selecionar a branch e confirmar o cabeçalho" (passo 2b, verificado pelo KI-029).
- **U1. Adoção de País:** Data Designer, **+**, **Data Types**, marcar só `BRC-Core-Data-Pais` (nunca a `History-`), OK. **Fonte:** playbook, passo 3 (documentação de Pega e fórum, citados no playbook; a documentação é versão antiga).
- **U2. Configure source de País:** aba Records do data object, **Configure source**, *Local data storage*. **Fonte:** playbook, passo 4.
- **U3. Adoção de Estado:** igual a U1, marcando `BRC-Core-Data-Estado`. **Fonte:** playbook, passo 3.
- **U4. Configure source de Estado:** igual a U2. **Fonte:** playbook, passo 4.
- **U5. Referência Estado → País:** criar o campo de referência no Data Designer (tipo Reference, apontando para País). **Fonte:** playbook, "Padrão gerado pelo Data Designer para referência". **Atenção:** o padrão registrado usa o parâmetro `.Pais.Name` (chave antiga, `Name`). País agora usa `pyGUID`. **Não verificado** qual parâmetro o Data Designer gera com a chave `pyGUID`. Conferir antes de aceitar.
- **U6. Verificar a referência:** Settings → Database information. **Fonte:** citado no `status.md` e no ROADMAP (E6), **procedimento não detalhado no playbook**.
- **U7. Teste de gravação de Estado com País:** grade de Records do Estado, escolhendo um País. **Fonte:** ToDo 4 do `status.md`; **procedimento de tela não registrado no playbook**.
- **U8. Relato:** você me envia os textos dos cabeçalhos, os prints e o resultado de U6 e U7. Registro em tempo real no playbook como relato do operador.

*Fora do marco 1 (não entra agora):* lista visível, Insight, página `<X>Page` e aba do RecordManager (camada de manutenção, `aguardando relato do operador` no playbook).

### 16) Leitura após "Configure source de País" pelo operador (2026-11-16, só leitura, contexto Core)

- **Relato (operador):** Branch development ligado em LOCAL003; adoção de País pelo show/hide; Configure source (Local data storage) na aba Records. Sem salvar fora do fluxo.
- **`list-rules` branch-only LOCAL003, por tipo:**
  - `Rule-Obj-Class`: 4 regras (País, Estado, e as duas History-). Sem mudança.
  - `Rule-Declare-Pages`: `D_País` e `D_PaísList`, versão `01-01-01`, `Core_Branch_LOCAL003`.
  - `Rule-ClassMetadata`: `BRC-Core-Data-Pais`, `Core_Branch_LOCAL003`.
  - `Rule-DataObject`: `País` e `Estado`, `Core_Branch_LOCAL003`.
  - `Rule-Obj-Property`, `Rule-UI-View`, `Rule-UI-Insight`, `Rule-UI-View-LandingPage`: vazios (`NO_VISIBLE_RULES`).
  - `Data-Admin-DB-Table` por `list-rules`: BACKEND_FAILURE (tipo não aceito pela listagem). A tabela foi lida por `get-rule` e busca.
- **Tabela:** `DATA-ADMIN-DB-TABLE BRC-CORE-DATA-PAIS`: `pyTableName` = `pr_brc_core_data_pais_98393`, `pyDatabaseName` = `CustomerData`, `pyRuleSetName` = `Core_Branch_LOCAL003`. Colunas não retornadas pela regra. Chave `pyGUID` (ver `D_País`, `pyAltKeyStorageField`).
- **`D_País` (`RULE-DECLARE-PAGES D_PAÍS #20261116T164546.377 GMT`):** `pyPageType` = savable, `pyType` = loadonly, fonte `ObjOpen` (Local data storage), parâmetro `pyGUID` obrigatório. Três save options.
- **Estado:** `RULE-DATAOBJECT ESTADO #20261116T164150.060 GMT` existe (adotado, não relatado). Sem tabela, sem data page, sem class metadata na branch.
- **Base:** não verificado. Nenhuma regra fora de `Core_Branch_LOCAL003` na listagem da branch. Não há listagem por ruleset base. Checagem de base depende de busca depois da primeira propriedade (decisão do mantenedor).
- **Chave de Localization:** não verificada (chave não encontrada no contexto Core).
- **Estado final:** Proc (confirmado por `list-available-applications` ao final).

### 17) Propriedades Name (País) e Name/Sigla (Estado) em LOCAL003 (2026-11-16): **criadas**; efeito colateral na Localization (branch)

- **Pré:** Configure source de Estado feito pelo operador (relato; tabela `pr_brc_core_data_estado_c404d`, banco CustomerData; colunas na grade: GUID, Label, Work Queue). Contexto Core declarado. Leitura do skill `rules-rule-obj-property` (stub e authoring notes) antes da chamada.
- **Chamadas (uma por propriedade, sem retry, sem erro):**
  1. `BRC-Core-Data-Pais.Name`: `RULE-OBJ-PROPERTY BRC-CORE-DATA-PAIS NAME #20261116T165252.187 GMT`. `pzEntryCode` = sTN256. `pyRuleSet` = `Core_Branch_LOCAL003`, 01-01-01.
  2. `BRC-Core-Data-Estado.Name` (só depois de 1 OK): `RULE-OBJ-PROPERTY BRC-CORE-DATA-ESTADO NAME #20261116T165302.953 GMT`. sTN256. `Core_Branch_LOCAL003`.
  3. `BRC-Core-Data-Estado.Sigla` (depois de 2 OK): `RULE-OBJ-PROPERTY BRC-CORE-DATA-ESTADO SIGLA #20261116T165309.766 GMT`. sTN256. `Core_Branch_LOCAL003`.
- **Payload usado:** `pxObjClass`, `pyPropertyName`, `pyLabel` ("Nome" ou "Sigla"), `pyClassName`, `pyPropertyMode` = String, `pyStringType` = Text, `pyMaxLength` = 256 (não definido no pedido; tamanho a confirmar), `pyStreamName` = pxTextInput, `pyDescription`.
- **`list-rules` (Rule-Obj-Property, branch-only LOCAL003):** 3 propriedades, todas em `Core_Branch_LOCAL003`.
- **Localization (hipótese do KI-029):**
  - Criou-se **nova instância na branch**: `RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS #20261116T165252.256 GMT`, `pyRuleSet` = `Core_Branch_LOCAL003`, 01-01-01, 69 ms depois da criação de País.Name. Seu `pxLocaleJson` tem `BRC-Core-Data-Pais.Name` e, na leitura seguinte, também `BRC-Core-Data-Estado.Name` e `Sigla`. `pzOriginalInstanceKey` = a instância de 20261113.
  - **Base:** `RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS #20261113T201721.609 GMT` (`pyRuleSet` = `Core`, 01-01-02) continua com a mesma chave. Não houve nova instância na base. O efeito colateral **caiu na branch**.
  - **Não verificado:** Core 01-01-01 e BRC 01-01-01 para `pyFieldLabels` (a busca cobriu todas as versões; só apareceram as instâncias já conhecidas e a da branch).
- **Tabela:** `DATA-ADMIN-DB-TABLE` não lista colunas. **Não verificado** se `Name`/`Sigla` virou coluna. Só pela grade de Records ou Settings → Database information.
- **Limitações desta rodada:**
  - A chave de Localization foi achada por busca (`pyFieldLabels`, `Rule-UI-Localization`), não por palpite.
  - Não há listagem de regras por ruleset base ou por data. A checagem de base é por chave conhecida e por busca.
- **Estado final:** Proc (confirmado).

### 18) Grade de Records de País e Estado não mostra Name (leitura, 2026-11-16, só leitura)

- **Registro prévio (harness):** `status.md` (linha ~52) já registrava que o `DataTableEditorReport` de Estado não contém `Pais` e que o relatório não foi regenerado com a propriedade. Não havia registro sobre colunas da grade de Records nem sobre `pyColumnInclusion`.
- **`list-rules` Rule-Obj-Report-Definition (branch LOCAL003):** 2 relatórios, ambos `DataTableEditorReport`: País (`#20261116T164546.029 GMT`) e Estado (`#20261116T165151.833 GMT`).
- **Relatório de País (`get-rule` full):** `pyListFields` com 14 campos, sem `.Name`. `pyUIFields`: `.pyGUID` oculto (`pyHide` = true), `.pyLabel` e `.pyRouteToWorkbasket` visíveis. Fonte `pyReportDBType` AlternateNonReplica. `pyRowKeys` = `.pyGUID`.
- **Relatório de Estado (`get-rule` full):** mesma lista de 14 campos, sem `.Name` nem `.Sigla`. `.pyGUID` visível (`pyHide` = false).
- **Criados antes das propriedades:** País 16:45:46, Estado 16:51:51. Propriedades: `País.Name` 16:52:52, `Estado.Name` 16:53:02, `Estado.Sigla` 16:53:09. **Nenhum relatório foi regenerado depois.**
- **Origem das colunas:** `pyLabel` (`@baseclass`, `pyColumnInclusion` = Required); `pyGUID` (`@baseclass`, `pyColumnInclusion` vazio); `pyRouteToWorkbasket` (`@baseclass`, Pega-Survey, `pyColumnInclusion` vazio). A propriedade `Name` criada por MCP não tem `pyColumnInclusion`.
- **O que a leitura sugere:** a grade usa o relatório gerado na adoção, com colunas fixas. Propriedades criadas depois não entram nele. Isso bate com o relato da grade (Label, Work Queue, Delete; sem Name).
- **Não concluído:**
  - Se `pyColumnInclusion` na propriedade faz a coluna entrar em uma regeneração. Não verificado.
  - Se o Visual data model usa o relatório ou a propriedade. Não verificado.
  - Como regenerar ou editar o relatório pela ferramenta. Não há ferramenta de escrita de report definition nesta rodada, e não se pediu.
  - Se "Brasil" em Label está ligado ao mesmo motivo. Não verificado.
- **Não houve escrita.** Nenhuma regra alterada.

### 19) Campo Teste (UI) e relatório da grade de País (leitura, 2026-11-16, só leitura)

- **Relato:** campo `Teste` criado pela UI (Data Model > + Add Field) em País. Apareceu na grade. `Name` (MCP, 16:52) não apareceu.
- **Propriedade `Teste`** (`RULE-OBJ-PROPERTY BRC-CORE-DATA-PAIS TESTE #20261116T170343.573 GMT`, 17:03:43, `Core_Branch_LOCAL003` 01-01-01):
  - Mesmo tipo e tamanho de `Name` (String/Text, 256, sTN256, pxTextInput).
  - **Diferenças em relação a Name:** `pyDescription` vazio; `pyColumnInclusion` presente e vazio (Name não tem o campo); `pyAdvancedPropType`, `pyDataRetrievalType` e `pyIsNonTransient` ausentes (Name tem); `pyUseForLocalization` "false" (Name vazio); campos de IA e de página presentes (`pyEnableAIAssistance`, `pyConfidenceThreshold`, `pyPredictionFieldName`, `pySourceProperty`, `pyPagesAndClasses`), que Name não tem.
- **Relatório `DataTableEditorReport` de País:** mesma chave `#20261116T164546.029 GMT`, **alterado no lugar** às 17:03:44. `pyListFields` com 15 campos (inclui `.Teste`); `pyUIFields` com `.Teste` visível. `.Name` continua fora. Checksum mudou; número de índice passou de 33 para 35.
- **Outras mudanças desde 17:00 na branch:** nenhuma além de Teste e da edição do relatório. Localization sem nova instância.
- **Hipótese (não verificada):** o caminho da UI (Add Field) atualiza o relatório da grade; o `create-rule` de propriedade feito por MCP não atualiza. Não há como verificar pelo MCP o mecanismo da UI.
- **`create-rule` / `update-rule` em `Rule-Obj-Report-Definition`:** não executado. Skill existe (`rules-rule-obj-report-definition`). Nome exato do tipo: `Rule-Obj-Report-Definition`. Suporte pelo servidor: não verificado.
- **Não verificado:** `Data-Admin-DB-Table` (coluna `Teste`?); rulesets base; Rule-UI-*.
- **Não houve escrita.**

### 20) Tentativa de `update-rule` do relatório de País para incluir Name (2026-11-16, escrita autorizada uma vez): **erro**

- **Snapshot:** `scratchpad/report-pais-original.json` (cabeçalho e listas `pyContent.pyFields.pyListFields` e `pyUI.pyBody.pyUIFields`).
- **Diff proposto e mostrado antes da chamada:** uma entrada nova em cada lista, copiando `.Teste` (`pyFieldName` `.Name`, `pyFieldLabel` "Nome"). Não tocado: `pyChart.pxResults` (que tem a entrada de Teste).
- **Chamada:** `update-rule`, key `RULE-OBJ-REPORT-DEFINITION BRC-CORE-DATA-PAIS DATATABLEEDITORREPORT #20261116T164546.029 GMT`, `branchID` LOCAL003, patch por posição (15 `{}` + entrada na posição 15 em cada lista).
- **Erro exato:** `500 Internal Server Error: "... pyExecutionError Rule update failed Update record failed: .Name is Unexposed Property Unexposed properties cannot be selected for classes mapped to external tables Release on commit locks for "20261116T170822.380 GMT" is not empty. ..."`
- **Leitura depois:** relatório com a mesma chave (`#20261116T164546.029 GMT`), `Core_Branch_LOCAL003` 01-01-01, sem nova versão. Sem outra mudança na branch (listagem de Obj-Property, Obj-Class e Obj-Report-Definition).
- **Leitura do erro (não confirmada):** `.Name` não é propriedade exposta (sem coluna na tabela). Relacionado ao caminho da UI, que expõe a coluna ao criar Teste. **Não verificado:** se há outro caminho para expor Name por MCP, e o significado de "Release on commit locks ... is not empty".
- **Sem retry.** Nenhuma escrita em base. Nenhum ruleset base mencionado.
- **Consequência:** a grade de País não mostra Name e não há como incluí-la por MCP com este payload. A decisão de expor Name é da UI (Data Model) ou de nova investigação.

### 21) Caminho do agente interno via `create-case` (`Pega-Authoring-DataObject`, 2026-11-16): caso criado, sem perform-action

- **Preferência do operador (lida antes):** Core `pyBranch` = LOCAL003, `pyBranchDevToggle` = true (ligada). Confirmada por `get-application`.
- **Chamada:** `create-case`, `caseTypeID` = `Pega-Authoring-DataObject`, sem `content`, contexto Core declarado, uma vez, sem retry. **Resultado:** `status: created`, `caseID: PEGA-AUTHORING PXDO-2`, `status: In Build`, estágio `Authoring`, passo `Collect Rule Defaults` (`pzCollectRuleDefaults`, FlowAction). Erro: nenhum.
- **`get-case-details` (lido):** `pxApplication` = Core 01.01.01. Sem campo de branch (`pyBranchID` não aparece no caso). `pyCandidateObject` (classe `PegaBlueprint-Data-CandidateDataObjects`) vazio.
- **`get-assignment` (lido), passo `ASSIGN-WORKLIST PEGA-AUTHORING PXDO-2!PZCOLLECTRULEDEFAULTS`:**
  - Ação: `pzCollectRuleDefaults` (FlowAction).
  - Campos (3):
    - `.pyCandidateObject.pyLabel` (TextInput, vazio).
    - `.pyCandidateObject.pyDescription` (TextInput, vazio).
    - `.pyCandidateObject.pyCandidateFields` (multirecordlist, tabela vazia), com colunas `.pyLabel` (TextInput, máximo 64), `.pyDataType` (TextInput), `.pyDescription` (TextInput), `.pyIsPrimaryField` (Checkbox) e `.EmbedListUUID__`. Permite incluir e excluir linhas.
  - Obrigatórios: nenhum marcado no schema.
  - `recommendedSkills`: `methodology-dx-api-assignment-action`.
- **O que os campos sugerem sobre o ruleset:** nenhum campo de classe, ruleset ou branch aparece no passo. A escolha de classe e de propriedades está em `pyCandidateFields`. **Onde as regras cairiam: não verificado.** O caso não traz `pyBranchID`. A hipótese de que o agente usa a preferência do operador (LOCAL003 ligada) não foi verificada.
- **Nada foi gravado** em regra. O caso `PXDO-2` ficou aberto em `In Build` (não há ferramenta para cancelar; limpeza na UI).
- **`perform-action`:** não chamado. Contexto voltou a Proc (confirmado).

**Comparação curta com o nosso caminho híbrido**

| Aspecto | Agente interno (`Pega-Authoring-DataObject`) | Nosso híbrido (MCP + UI) |
|---|---|---|
| Entrada | `create-case` sem campos de branch; passo `Collect Rule Defaults` | `create-case` de `PegaAccel-GenAI-ChangeRequest` + `perform-action` em `pyCaptureChangeRequest` com `pyBranchID` |
| Branch | Não aparece no caso. Ruleset de gravação: **não verificado** | Explícita (`pyBranchID` = LOCAL003); preferência do operador pode sobrescrever |
| Classe | Campos de candidato (`pyLabel`, `pyDescription`). Criação de classe: **não verificado** (não executado) | `create-rule` `Rule-Obj-Class` com `pyClassGroupIndicator` = NOCLASSGROUP e sem `pyKeyDefList` (verificado) |
| Propriedades | `pyCandidateFields` com `pyDataType`. Tipo gerado: **não verificado** | `create-rule` `Rule-Obj-Property` com `sTN256` (verificado) |
| Grade (report) | **Não verificado** | Relatório não aceita `.Name` (`.Name is Unexposed Property`, seção 20); `Teste` entrou pela UI |
| Adoção e Configure source | **Não verificado** | Manual na UI (passos 3 e 4 do playbook) |
| Gate de base | Não verificado | Nenhuma escrita em base (verificado em todas as tentativas) |
| Limitação de propriedades não expostas | Não verificado | **Presente**: `Name` não entra na grade por MCP |

- **Não verificado (resto):** se o caso leva à criação de classe e propriedades; se o flow respeita a preferência de branch; tipos gerados; comportamento da adoção.

### 22) Caminho do agente interno: campos, pipeline de ruleset e content proposto para Cidade (2026-11-16, só leitura, sem perform-action)

**1) Campos do passo (`get-assignment` de PXDO-2):**
- `.pyCandidateObject.pyCandidateFields[].pyDataType`: **TextInput livre**, sem picklist no schema retornado. Valores permitidos: **não verificado**.
- `.pyIsPrimaryField`: **Checkbox**. Sem campo de referência a outro data object no schema. Como o tipo "referência a Estado" seria expresso: **não verificado**.
- `pyLabel` (máximo 64), `pyDescription` (TextInput), `.EmbedListUUID__` (Text).

**2) Onde as regras caem (lido em `PEGABLUEPRINT-DATA-CANDIDATEDATAOBJECTS PZCREATEDATAOBJECT`, `Pega-Comp-Blueprint` 01-01-02, lido do arquivo salvo):**
- Parâmetros da activity: `rsName`, `rsVersion`, `branchID` (IN, STRING). Sem valor próprio: vêm do chamador.
- `PEGA-AUTHORING-DATAOBJECT PZCREATEDATATYPE` (`Pega-Comp-GenAI` 01-26-12), que chama `pzCreateDataObject`: passa `AppName` = "", `AppVersion` = "", `branchID` = "", `rsName` = "", `rsVersion` = "". **Ou seja, o agente interno não passa ruleset nem branch explícitos.**
- `pzCreateDataObject` → `Call pzCreateNewDataType` ("create data class without local source"): `BranchID` = `param.branchID`, `RuleSetName` = `param.rsName`, `RuleSetVersion` = `param.rsVersion`, `Commit` = true, `skipSourceConfiguration` = true.
- Descrição do parâmetro `BranchID` em `pzCreateNewDataType` (lida no mesmo arquivo): "Branch ID. If this branch RS doesn't exist and Commit=true, API will create the branch RS/V for you if needed. Do not append the branch name to the RuleSetName." **Isto explica a criação do ruleset na primeira escrita** (seção 13).
- `pxInitializePrimaryFields`, `pzAssociateDataTypeWithApplication`: mesmos `BranchID`, `RuleSetName`, `RuleSetVersion` do chamador.
- `pzCreateLocalDataStorage` (`OverrideRuleset`: "Override ruleset instead of looking at data designer context settings"): o ruleset padrão vem do **contexto do Data Designer**, não de parâmetro. **Não verificado** se esse contexto é a preferência de branch do operador.
- Views de landing (`Generate landing page views and add to RecordManager view in portal`), via Java com `ParameterPage`.
- **Conclusão (limitada):** o ruleset/branch é **resolvido pelo contexto da sessão** quando o chamador não passa valor. Não dá para concluir, só pela leitura, se a resolução usa a preferência de branch do operador. **Não verificado.**

**3) Síncrono ou fila:** as activities lidas são **sequências de `Call`** e `Java` na mesma thread (sem passo de agendamento, `Queue` ou job). O `perform-action` não foi chamado; **não verificado** o comportamento real do `perform-action` (síncrono ou não).

**4) Content proposto para `perform-action` da Cidade (NÃO executado):**
- `assignmentID`: `ASSIGN-WORKLIST PEGA-AUTHORING PXDO-2!PZCOLLECTRULEDEFAULTS`
- `actionID`: `pzCollectRuleDefaults`
- `content` (campos de candidato):
  `{"pyCandidateObject": {"pyLabel": "Cidade", "pyDescription": "Cidade pertence a Estado. Nome único dentro do Estado."}}`
- `pageInstructions` (APPEND na lista de campos):
  `[{"instruction": "APPEND", "target": "pyCandidateObject.pyCandidateFields", "content": {"pyLabel": "Name", "pyDataType": "Text", "pyDescription": "Nome da cidade", "pyIsPrimaryField": true}}]`
- **Pontos não verificados:** (a) `pyDataType` = "Text": o schema não lista valores, então o valor é **palpite** e não deve ser usado sem confirmação. (b) Campo de referência a Estado: **não permitido pelo schema lido** (`pyDataType` é texto livre e não há tipo de referência). **Proposta: só `Name`**, como você pediu.
- **Efeito colateral esperado pela leitura:** `pzGenerateViews` roda **somente se** `Application.pyIsConstellationApp` (Core = `true`): o passo gera views (lista e landing). Isso é o que o operador fez à mão na camada de manutenção. **Consequência para a Cidade:** o caminho do agente interno pode gerar views automaticamente na Core. **Não verificado** no caso real.

**Comparação com o nosso híbrido (para os campos de grade):**
- O agente interno gera a classe com `pzCreateNewDataType` e chama `pzGenerateFields` para propriedades. **Não verificado** se as propriedades geradas ficam expostas à tabela (a limitação da seção 20 é de propriedade não exposta).

### 23) Caminho do agente interno via create-case: `perform-action` da Cidade (2026-11-16, escrita autorizada uma vez)

- **Pré:** Core `pyBranch` = LOCAL003, `pyBranchDevToggle` = true (lido por `get-application`).
- **Chamada:** `perform-action`, `assignmentID` = `ASSIGN-WORKLIST PEGA-AUTHORING PXDO-2!PZCOLLECTRULEDEFAULTS`, `actionID` = `pzCollectRuleDefaults`, `content` = `{"pyCandidateObject": {"pyLabel": "Cidade", "pyDescription": "Cidade pertence a Estado. Nome único dentro do Estado."}}`, `pageInstructions` = APPEND em `pyCandidateObject.pyCandidateFields` com `pyLabel` "Name", `pyDataType` "Text", `pyDescription` "Nome da cidade", `pyIsPrimaryField` true.
- **Resultado:** `action performed` ("Thank you! The next step in this case has been routed appropriately."), ~8,3 s. Sem erro. Sem retry.
- **Síncrono:** sim. O caso foi a `Complete` (`Resolved-Completed`) dentro da mesma chamada (`pzCollectRuleDefaults` 17:15:24; `pzCreateRuleAIAssistant` 17:15:24–17:15:32).
- **Regras (todas `Core_Branch_LOCAL003` 01-01-01):** classe `BRC-Core-Data-Cidade`; propriedade `Name` (texto, primário, 256); `D_Cidade`, `D_CidadeList`; class metadata; data object `Cidade`; relatório da grade; views `CidadePage`, `pyEdit`, `Cidade` (lista), `pyPrimaryFields`, `pyDataPreview`, `pyDetails`; Insight `Cidade` (Rule-UI-Insight); `History-BRC-Core-Data-Cidade` (automática).
- **`Name` no relatório de Cidade:** **aparece** em `pyListFields` e `pyUIFields`. Diferente de País (seção 20). Causa não verificada.
- **Tabela:** `pr_brc_core_data_cidade_22251` (`CustomerData`). Colunas não verificadas.
- **Localization:** sem instância nova.
- **Comparação com o híbrido:**

| Aspecto | Agente interno (perform-action) | Híbrido (MCP + UI) |
|---|---|---|
| Passos | Um perform-action; resolve sozinho até Complete | Vários: classe, propriedades, adoção e Configure source na UI |
| Síncrono | Sim, dentro da chamada | Não se aplica |
| Views e Insight | Gerados automaticamente (Core é constellation) | Manuais na UI (playbook, camada de manutenção) |
| Name na grade | **Sim** (no relatório de Cidade) | **Não** (País: `update-rule` falhou, "Unexposed") |
| Ruleset/branch | Do contexto da sessão (LOCAL003 ligada); parâmetros vazios | Explícito (`branchID`) |
| Tabela física | Criada (`pr_brc_core_data_cidade_22251`) | Criada no Configure source (UI) |
| Riscos | Gera mais regras que o desenho aprovado; views extras | Lento; dependência da UI |

- **Não verificado:** coluna `Name` na tabela da Cidade; se as views geradas estão no escopo aprovado do marco; se o agente respeitou a preferência de branch (todas as regras estão em LOCAL003, o que é consistente com isso, mas não prova a causa).
- **Não houve escrita em base.** Nenhuma regra fora de `Core_Branch_LOCAL003` na listagem.

### 24) Caminho do agente interno via create-case: onde a aba da Records Manager foi gravada, pyDataType e Insight/view (2026-11-16, só leitura)

**1) Aba "Cidade" do Records Manager**
- **Regra que contém a aba:** `RULE-UI-VIEW-LANDINGPAGE BRC-CORE-UIPAGES RECORDMANAGER #20261116T171528.827 GMT` (landing `RecordManager`, classe `BRC-Core-UIPages`). **Ruleset `Core_Branch_LOCAL003`, versão `01-01-01`.** Conteúdo: `Tabs` (Region) com `CidadePage` (DeferLoad, label "@L Cidade"); template `TabbedPage`; `pyBaseRule` false. Criada às 17:15:28, durante a execução do PXDO-2.
- **Quem gravou:** `pzCreateUIPageForData` (`RULE-OBJ-CLASS`, `Pega-Comp-Blueprint` 01-01-02) cria a landing da harness, e depois chama `pzSaveRecordManagerLP` ("Create RecordManager and add view created above"; passa `TabViewLabel` e `TabViewName`).
- **`pzSaveRecordManagerLP`:** `@BASECLASS`, `pyRuleSet` = **`Pega-Comp-Blueprint` 01-01-02**, status Final. **Não é** Core, Comp, Proc, BRC nem PegaRULES. Descrição: "Create/update RecordsManager view with/without tab, and add it to the portals." **Não verificado** o corpo do método: o alvo exato da escrita (a landing `RecordManager` em `Core_Branch_LOCAL003`, presumivelmente pelo contexto da sessão) não foi lido.
- **Violação de "tudo na branch"? Não encontrada.** A landing `RecordManager` que contém a aba está em `Core_Branch_LOCAL003`. Não há outra instância de `RecordManager` (busca em todas as aplicações retornou só esta). Mas a escrita passou por uma activity de ruleset `Pega-Comp-Blueprint` (componente da Pega): **não verificado** se alguma parte foi para base.
- **Limite:** a busca por tipo `Rule-UI-View-LandingPage` funciona com `ruleType` explícito (diferente de `list-rules`, que não lista o tipo).

**2) pzGenerateFields e pyDataType**
- `pzGenerateFields` (`PEGABLUEPRINT-DATA-CANDIDATEDATAOBJECTS`, `Pega-Comp-Blueprint` 01-01-02) chama `pzBulkPrepareFields` → `pzPrepareFieldForGeneration` → `pzBulkCreateFields` (Type = "DataObjects") e `pzGenerateViews` (só se `Application.pyIsConstellationApp`).
- **Valores de `pyDataType` reconhecidos:** **não verificado.** Não achei lista de valores nem o `switch` de tipos em `pzBulkPrepareFields` (o corpo que li é de ordenação e de páginas auxiliares). `pzPrepareFieldForGeneration` não foi lido.
- **Referência a outro data object: forma encontrada, pelo código Java de `pzBulkPrepareFields` (trecho lido):** o helper `handleReferenceScalarField` só age quando o campo tem `pyReferenceScalarField` = "true", e usa `pyReferencedDataObject` (nome do data object referenciado). A referência é declarada por **esses dois campos**, **não** por `pyDataType`. Trecho: `if (!"true".equals(tools.getStepPage().getString("pyReferenceScalarField"))) return; String refDataObj = tools.getStepPage().getString("pyReferencedDataObject");`. O helper grava `pxAliasFor` com `.<DataObject>.<Propriedade>`. **Mas:** a ação só roda se `EnableEmbeddedDataSupportBloblessDataTypes` estiver **desligado** e se o campo for chave candidata; e o agentView do passo **não expõe** `pyReferenceScalarField` nem `pyReferencedDataObject`. **Não verificado** se o `perform-action` aceita esses campos.

**3) Insight e view "Cidade List"**
- `Cidade` (Rule-UI-Insight, `a3b11da9-bd63-460b-819c-f7f888ba7ced`): `Core_Branch_LOCAL003`, 01-01-01 (`list-rules`, branch-only).
- `Cidade List` (Rule-UI-View, `BRC-Core-UIPages`, `RULE-UI-VIEW BRC-CORE-UIPAGES CIDADE #20261116T171527.863 GMT`): `Core_Branch_LOCAL003`, 01-01-01 (`list-rules`, branch-only).
- Demais views de Cidade (`CidadePage`, `pyEdit`, `pyPrimaryFields`, `pyDataPreview`, `pyDetails`): todas `Core_Branch_LOCAL003` 01-01-01.

**Comparação curta com o híbrido (para a receita principal):**

| Item | Agente interno (create-case + perform-action) | Híbrido (MCP + UI) |
|---|---|---|
| Aba RecordManager | Gravada automaticamente na landing `RecordManager` de `Core_Branch_LOCAL003` | Manual na UI (camada de manutenção) |
| Views e Insight | Gerados em `Core_Branch_LOCAL003` | Manuais |
| Referência | Declarada por `pyReferenceScalarField` / `pyReferencedDataObject` (não exposto no agentView) | Padrão do Data Designer (manual) |
| Name na grade | Sim | Não por MCP para País |
| Ruleset de escrita | Contexto da sessão (branch ligada) | `branchID` explícito |

### 25) Referência a outro data object pelo agente interno: como `pyReferenceScalarField` e `pyReferencedDataObject` são usados (leitura, 2026-11-16, sem escrita)

Fonte: `pzBulkPrepareFields` (`PEGABLUEPRINT-DATA-CANDIDATEDATAOBJECTS`, `Pega-Comp-Blueprint` 01-01-02, `#20260420T192834.617 GMT`), lida nesta sessão. **Quem chama:** `pzGenerateFields` (mesma classe, `#20260420T192834.921 GMT`), passo "Call pzBulkPrepareFields" (lido em `pySteps`).

**1) Quem chama e em que contexto.** `pzGenerateFields` chama `pzBulkPrepareFields` depois de montar `fieldPagesForData` (lista de páginas de campo). O corpo de `pzBulkPrepareFields` itera `.pyCandidateFields`, e a `tools.getStepPage()` de cada iteração é **uma linha de campo candidato**. Por isso `pyReferenceScalarField` e `pyReferencedDataObject` são lidos **da linha do campo**, não do objeto.

**2) Condição de execução (trechos):**
- Primeiro passo Java ("Handle mapping CRUD URLS for external data objects"): `isExternalModel = myStepPage.getBoolean("pyIsExternalModel"); if (!isExternalModel) { isOASDataObject = false; return true; }`. O passo tem `pyStepsPreCondition` = "false". **Não verificado** se `isExternalModel` é definido por outro caminho em objetos internos.
- Passo Java "Prepare the field pages for existing fields - External only": **pré-condição `local.isExternalModel`** (`pyStepsPreCondParamsWhen`; verdadeiro → executa; falso → pula). Dentro dele:
  ```
  boolean isReferenceFieldSupported = Boolean.parseBoolean(
    pega_rules_utilities.getDataSystemSetting("Pega-RULES", "EnableEmbeddedDataSupportBloblessDataTypes", "false"));
  if (!isReferenceFieldSupported && isCandidateKeyField && !isOASDataObject) {
    helper.handleReferenceScalarField(className, fieldLabel);
  }
  ```
- **Resumo da condição:** o helper de referência roda só se (a) `isExternalModel` for verdadeiro (pré-condição do passo), (b) `EnableEmbeddedDataSupportBloblessDataTypes` estiver **desligado** (default "false" no código, se a configuração não existir), (c) o campo for **chave candidata** (`isCandidateKeyField`, pelo `CandidateKeys.pyName`), e (d) não for OAS.
- **Valor atual da configuração `EnableEmbeddedDataSupportBloblessDataTypes` no Pega-RULES: não verificado** (não li o Data System Setting).

**3) O que o helper recebe e faz (`handleReferenceScalarField`):**
- Só age se `tools.getStepPage().getString("pyReferenceScalarField")` for **"true"**.
- `refDataObj` = `tools.getStepPage().getString("pyReferencedDataObject")`. **Tipo do valor (label, nome de classe ou nome do data object) não verificado;** o código só concatena.
- `propName` = `pega_desktop_pxrulemanagement.pzMakeRecordID(fieldLabel, "Rule-Obj-Property")`: o ID da propriedade é derivado do **label** do campo. Formato do ID: **não verificado**.
- Abre o `Rule-Obj-Property` de `className` com `pyPropertyName` = `propName`, e grava `.pyQualifier(pxAliasFor)` = `"." + refDataObj + "." + propName` (comentário do código: "Format: .<ReferencedObject>.<PropertyName>"). Depois chama `pxUpdateRecord` com **`Commit` = "false"**. **Não verificado** se o `Commit` false persiste a alteração.
- **Efeito:** escreve (ou tenta escrever) **regra de propriedade** na classe. Ruleset de escrita: **não verificado**.

**4) Pode entrar no `pageInstructions` de `pyCandidateFields` no perform-action?**
- O agentView do passo **não expõe** `pyReferenceScalarField`, `pyReferencedDataObject`, `pyIsExternalModel` nem `pyGUID`. O schema retorna só `pyLabel`, `pyDataType`, `pyDescription`, `pyIsPrimaryField` e `EmbedListUUID__`.
- **Não verificado** se o `perform-action`/`pageInstructions` aceita propriedades fora do agentView. (Pelo código, a linha de campo *tem* esses atributos, então o servidor os conhece; a aceitação pelo DX API não foi testada.)

**5) Conclusão para referência de Bairro → Cidade (objeto interno):**
- Pelo passo de pré-condição, o helper **não** deve rodar para um objeto **interno** (Bairro não é externo). Portanto, **`pyReferenceScalarField` e `pyReferencedDataObject` não criam a referência para objeto interno.** Isso é uma leitura do código, **não testada**.
- O padrão de referência de Estado → País que o operador gerou pelo Data Designer (playbook, 2026-11-13) usa outra forma: `pzEntryCode` `S!NBRC-Core-Data-Pais`, `pyIsReference` true, `pyDataObject` `D_País`, `pyDOParamList` com a chave do pai. **Não sei se o agente interno gera esse mesmo padrão** (não li o caminho de referência do Data Designer).
- **Faltam para montar a referência sem adivinhar:** (a) forma aceita de `pyDataType` para referência (Text e os demais valores não verificados); (b) se `pyReferencedDataObject` é label, classe ou D_; (c) se o helper de referência roda para objeto interno; (d) se o `pageInstructions` aceita os atributos de referência; (e) a configuração `EnableEmbeddedDataSupportBloblessDataTypes`.

**6) Proposta para Bairro (NÃO executada).** Content e pageInstructions só com o que foi lido:
- `content`: `{"pyCandidateObject": {"pyLabel": "Bairro", "pyDescription": "Bairro pertence a Cidade. Nome único dentro da Cidade."}}`
- `pageInstructions` (APPEND em `pyCandidateObject.pyCandidateFields`):
  `[{"instruction": "APPEND", "target": "pyCandidateObject.pyCandidateFields", "content": {"pyLabel": "Name", "pyDataType": "Text", "pyDescription": "Nome do bairro", "pyIsPrimaryField": true}}]`
- **Campo Cidade (referência): não montado.** Faltam os itens 5(a) a 5(e). Não vou adivinhar `pyDataType`, o nome do data object nem os atributos de referência. A alternativa conhecida é o Data Designer (manual), com o padrão do playbook. Confirmar no Pega antes de tentar pelo perform-action.

**Proposta para o preflight (não aplicada):** antes de criar um CR, conferir `pyBranchDevToggle` e `pyBranch` na aplicação e, se houver preferência, pedir confirmação. Depois de criar, ler `pyBranchID` do CR e comparar com o ID pretendido. Se diferir, parar antes do `perform-action`.

### Famílias de authoring `Pega-Authoring-*` (referência, 2026-11-16)

- Há 23 classes `Pega-Authoring-*` no ruleset `Pega-Comp-GenAI`. Só `Pega-Authoring-DataObject` foi testado de ponta a ponta (PXDO-2). As demais estão como "classe encontrada, não testada". Tabela e protocolo em `mcp-authoring-limits.md`, seção "Famílias de authoring".
- `list-available-authoring-workflows` **não existe no plugin 0.2.2** (as ferramentas carregadas em 2026-11-16 não incluem esse nome). Existia no 0.0.x.

### Referência Cidade -> Estado (leitura, 2026-11-16, só leitura, nada executado)

**Pergunta:** dá para criar a referência Cidade -> Estado (data reference, registro único) por MCP, na branch? **Resposta: não verificado.** Há o caminho do pipeline do Blueprint (lido no código), mas nenhum exemplo de propriedade de referência criada por MCP foi testado, e não há exemplo completo lido de data reference de data object.

**1. Exemplos reais de propriedade de referência (Page)**

- Lido com `get-rule` full: `RULE-OBJ-PROPERTY DATA-SAMLASSERTION-REFERENCELIST DATAREFERENCE #20180713T132745.504 GMT` (Pega-IntegrationEngine 08-01-01). Campos que a definem: `pyPropertyMode` = `PageList`, `pyPageClass` = `Data-SAMLAssertion-ReferenceType`, `pyStringType` = `Text`, `pyLabel` = `DataReference`, `pyDescription` / `pyUsage` (texto), `pyDataObject` e `pyDataRetrievalType` **ausentes**. É uma lista de página de classe, não de data object com data page.
- Blueprint: `PegaBlueprint-Data-CandidateDataFields` define o tipo de referência pelo `pyDataType` (ver item 3). O próprio `pyReferencedDataObject` é propriedade de texto (`pyPropertyMode` = String), não de referência.
- Não verificado: exemplo de propriedade Page com `pyDataObject` apontando para data object de produto ou BRC-*. Não busquei por `pyPageClass` em massa.

**2. Teste (UI) x Name (MCP)**

- `Name` de `BRC-Core-Data-Cidade` (MCP, `RULE-OBJ-PROPERTY BRC-CORE-DATA-CIDADE NAME #20261116T171530.091 GMT`, `Core_Branch_LOCAL003` 01-01-01): `pyPropertyMode` String, `pyStringType` Text, `pyMaxLength` 256, `pzEntryCode` sTN256, `pyColumnInclusion` vazio, `pyColumnIndexed` vazio, sem `pyAdvancedPropType` nem `pyDataRetrievalType`.
- `Name` de `BRC-Core-Data-Estado` (MCP, `#20261116T165302.953 GMT`, mesma branch): tem `pyAdvancedPropType` = MANUAL e `pyDataRetrievalType` = MANUAL, que o `Name` da Cidade não tem. Não sei por que os dois, criados por MCP, diferem. Não verificado.
- **Teste não aparece** em `BRC-Core-Data-Cidade` pelo MCP: `list-rules` (visibility `all-versions`, ownership `all`) retorna só `Name`; `search` por "Teste" com a classe retorna 0. Ou o campo está em outra classe, ou o índice do MCP não o enxerga. **Não verificado**; por isso não dá para comparar o que a UI grava.
- Conclusão: não consegui identificar, por leitura, o que a UI grava e o MCP não. Nos dois `Name` lidos, `pyColumnInclusion` e `pyColumnIndexed` estão vazios, então nenhum atributo lido explica a exposição da coluna. A exposição pode estar em outra regra (relatório ou tabela de dados). Não verificado.

**3. Pipeline do agente interno (lido no código de `pzBulkPrepareFields` e `pzPrepareFieldForGeneration`, Pega-Comp-Blueprint 01-01-02 e 01-01-01)**

- Tipo por `pyDataType` (em `pzPrepareFieldForGeneration`): `reference` (Page ou PageList), `case reference`, `embedded`, `attachment`, e escalar (demais).
- Para `reference`: `pyPageClass` recebe a classe do data object alvo, **só se** o alvo estiver no mesmo build: a referência `pyRefObjGUID` tem de estar em `pyDataObjectGuidMap` do Blueprint, o alvo ter `pySelected` = true e a classe não ser abstrata e poder gerar data view. Se não, o passo vai para `Clean`: **a propriedade não é criada**.
- `pyType` vira `Pega-Fields-Complex-Page` (single) ou `Pega-Fields-Complex-List` (`pyDataReferenceType` = list); `pyPropertyMode` vira `Page` ou `PageList`. Depois, `D_pzDataViewsForClass` encontra o `pyDataObject` (nome da data page) e `pzPopulateLookupDPInfoForReferenceData` preenche as informações da data page.
- Para escalar de referência (`pyReferenceScalarField` = true): a propriedade é String e recebe o qualificador `pxAliasFor` = `.<RefDataObj>.<PropName>`. Em `pzBulkPrepareFields`, quando `EnableEmbeddedDataSupportBloblessDataTypes` é false, chaves candidatas e não OAS, `handleReferenceScalarField` grava o `pxAliasFor` com `pxUpdateRecord` (Commit false). **Valor da configuração do sistema não lido.**
- **Objeto interno fora do build:** não encontrei outro caminho no pipeline. Quem cria a referência é o build do Blueprint, com o alvo no mesmo conjunto. Não verificado se o agente interno cria referência para data object já existente fora do build.

**4. Proposta de `create-rule` (NÃO executada)**

Antes de usar, ler o schema de `create-rule` (não foi lido nesta rodada). Payload proposto:

- `ruleType`: `Rule-Obj-Property`
- `className`: `BRC-Core-Data-Cidade`
- `ruleName`: `Estado`
- `branchID`: `LOCAL003`
- Campos: `pyLabel` = "Estado"; `pyDescription` = "Estado da cidade"; `pyPropertyMode` = `Page`; `pyPageClass` = `BRC-Core-Data-Estado`; `pyType` = `Pega-Fields-Complex-Page`; `pyDataObject` = nome da data page de Estado (**não verificado**; precisa existir); `pyDataRetrievalType` (**não verificado** o valor).
- Não incluir `pyStringType` nem `pzEntryCode` de String: são de escalar.

Faltaria, além da propriedade:

- Relatório da grade de Cidade com coluna `.Estado.<campo>` (**não verificado** o caminho de referência em relatório).
- Exposição da coluna. O erro "Unexposed Property" (`update-rule` em `DataTableEditorReport`, registrado na seção de Name) mostra que a coluna exige propriedade exposta; a forma de expor por MCP não foi verificada.
- View do registro (Rule-UI-View) com o campo Estado. Não verificado se o MCP cria a view com o campo.

**Risco de repetir a propriedade não exposta:** a propriedade pode ser criada, mas o relatório rejeitar a coluna, como aconteceu com Name. Mitigação: (a) depois do `create-rule`, `get-rule` full e comparar com o que o pipeline grava (`pyPropertyMode`, `pyPageClass`, `pyType`, `pyDataObject`); (b) só então tentar o relatório; (c) se o relatório falhar, parar e usar `+ Add Field` na UI, como no playbook. Tudo na branch.

**O que NÃO dá para concluir por leitura:**

- Se `create-rule` aceita `Page` com `pyPageClass` e `pyType`.
- O valor correto de `pyDataObject` e `pyDataRetrievalType` para Estado.
- Se a coluna do relatório `.Estado.*` aparece na grade, e o que a UI grava para isso.
- O que a UI grava para Teste e que o MCP não grava (Teste não apareceu no índice).
- Se o agente interno cria referência a data object existente fora do build.
- O valor de `EnableEmbeddedDataSupportBloblessDataTypes` no ambiente.

### Chave gerada pela receita principal: pyGUID, não Name (leitura, 2026-11-16, Core, só leitura)

**Pergunta:** a receita principal (`create-case` + `perform-action` em `pzCollectRuleDefaults`) gera `pyGUID` ou `Name` como chave? **Resposta: `pyGUID`.** Verificado na Cidade gerada pela receita (`BRC-Core-Data-Cidade`, `Core_Branch_LOCAL003` 01-01-01). Leitura feita com o contexto Core declarado; depois voltou a Proc.

Fatos lidos:

- Classe `RULE-OBJ-CLASS BRC-CORE-DATA-CIDADE`: `pyKeyDefList` = `Embed-ClassKeys` com `pyKeyCaption` = `ID` e `pyKeyName` = `pyGUID`. `pyAutogeneratedKey` = true. `pyCreateDedicatedTable` = true. Tabela gerada: `pr_BRC_Core_Data_Cidade_22251`. `pyClassGroupIndicator` = NOCLASSGROUP. `pyDerivesFrom` = `BRC-Core-Data`.
- `pyGUID` é herdada da classe base da plataforma (`RULE-OBJ-PROPERTY @BASECLASS PYGUID`, ruleset `Pega-RulesEngine`), com `pyIsClassKey` = true e `pyLabel` = "ID". `Name` é propriedade comum da classe (não chave).
- Data page savable `RULE-DECLARE-PAGES D_CIDADE` (`Core_Branch_LOCAL003`): parâmetro `pyGUID` (STRING, IN, obrigatório), `pyAltKeyStorageField` = `pyGUID`; `pyClassKeyValueList` = `pyGUID` → `param.pyGUID`; save plan `dbDelete` (quando `pyIsDelete`), `simplepatch` (quando `pyIsPatch`) e `simplesave` (sempre).
- Relatório `DataTableEditorReport` da Cidade (`RULE-OBJ-REPORT-DEFINITION BRC-CORE-DATA-CIDADE DATATABLEEDITORREPORT #20261116T171526.655 GMT`): a coluna `ID (required)` (`.pyGUID`) está com `pyHide` = true, ou seja, **oculta na grade**, mas é a chave de linha (`pyRowKeyInfo` = `.pyGUID`) e ordenação ASC. A coluna `Name` (`.Name`) está com `pyHide` = false, ou seja, **visível**. Isso responde a pergunta sobre a coluna da grade: o `pyGUID` existe, mas não aparece.
- Regra de dados `RULE-DATAOBJECT CIDADE` (`#20261116T171525.282 GMT`): `pyClassName` = `BRC-Core-Data-Cidade`, `pyPurpose` = Cidade, mesma ruleset.

Consequência para o harness:

- Para data object criado pela receita, a chave do registro é `pyGUID` (parâmetro da data page e chave de linha da grade). `Name` é só um campo comum.
- O que o playbook já dizia para País (chave `Name` definida antes da adoção) continua válido só para País. Para Estado e Cidade, a chave é `pyGUID` (ver Decisão A).
- **Não verificado:** se a receita gera `pyGUID` também em outros casos (só Cidade foi lida). Não verificado se `pyGUID` aparece na tela de Records do App Studio (só a grade foi lida).

## Referência e grade de Records (registro, 2026-11-16)

Mesmo conteúdo da seção de mesmo nome em `data-object-playbook.md`, com a evidência de leitura. Verificado = lido por `get-rule`/`list-rules` ou relato identificado. Não verificado = sem evidência.

- **Grade não mostra referência (verificado por leitura de regra, 2026-11-15):** `DataTableEditorReport` de Estado sem `Pais` em `pyListFields` nem em `pyUIFields` (seção 18, leitura de 2026-11-15). A criação de `Pais` pela tela é **relato da pessoa**, não evento lido pelo agente. Não verificado: releitura do relatório depois da referência; referência criada por `create-rule` e a grade.
- **Escalar pela UI entra na grade; `Name` por MCP não entra (verificado):** `Teste` (UI) em `pyListFields` e `pyUIFields` do relatório de País (seção 18, ~linha 935); `update-rule` com `.Name` falhou com `Unexposed Property` (seção 18, ~linha 947).
- **`update-rule` do relatório (não verificado o "sucesso sem gravar"):** o erro acima é o único registro. Reler o relatório depois de qualquer `update-rule` (`get-rule` full, `pyListFields` e `pyUIFields`).
- **Formulário com referência (não verificado pelo agente):** combobox e lista dos registros do pai quando o pai tem `Name`. Relato do mantenedor, sem registro de leitura.
- **Hipótese (não verificada):** a grade mostra só escalares. Confirmar em documentação oficial (backlog em `ROADMAP.md`).

## Contexto da escrita e referência Estado/Cidade (registro, 2026-11-16)

- **(1) O servidor valida o `branchID` contra a preferência de branch do contexto atual (verificado).** Com a sessão em Proc (preferência `BRC_Agent`), `create-rule` com `branchID` LOCAL004 foi recusado antes de gravar, com a mensagem: "supplied branchID 'LOCAL004' differs from the configured preferred branch 'BRC_Agent'. Retry with the preferred branch or update branch development preferences through D_pxSetBranchDevelopmentPreferences." Consulta posterior confirmou que nada foi gravado. Regra: toda escrita de regra de uma branch é feita no contexto da aplicação da branch (Core para LOCAL004), com `pyBranch` = essa branch e `pyBranchDevToggle` = true. Não usar `D_pxSetBranchDevelopmentPreferences` por conta própria.
- **(2) `pzEntryCode` `S*N` com `pyIsReference` = true (relato do mantenedor, formulário e persistência verificados por ele).** A propriedade País de Estado, gerada pela UI (`#20261116T202333.557 GMT`), tem `pzEntryCode` `S*NBRC-Core-Data-País`, `pyIsReference` = true, `pyIsAssociation` = true, `pyDataObject` `D_País`, `pyDataRetrievalType` AUTOMATIC e `pyDOParamList` `pyGUID` = `.País.pyGUID`. A propriedade Estado criada pelo agente em Cidade (`#20261116T205510.211 GMT`, LOCAL004) tem os mesmos atributos, com `pyDataObject` `D_Estado`. Verificado por leitura: `pzEntryCode` `S*NBRC-Core-Data-Estado`. Verificado por leitura e por gravação: views `pyPrimaryFields` e `pyEdit` de Cidade com o campo Estado (combobox, `D_EstadoList`, `.Estado.pyGUID`, `.Estado.Name`), sem aviso do servidor. Diferença: a de Cidade não tem a `Rule-Obj-Association` que a UI gerou para País (não verificado se é necessária). Contrário ao skill `rules-rule-obj-property` (que lista `S*N` como página única), segundo o mantenedor, o padrão funcionou no formulário e na persistência **só para Estado → País**. Para Cidade → Estado, a propriedade foi criada e lida; **formulário e persistência não foram testados**.
- **(3) Releitura antes de afirmar ausência.** A leitura de 2026-11-15 registrada em `mcp-limitations.md` (seção 18, e a referência em Estado) ficou desatualizada: a propriedade País de Estado existia na branch (`#20261116T202333.557 GMT`, criada pela UI) e não aparecia nas leituras anteriores. Regra: sempre reler (`search` com e sem acento, `list-rules` e `get-rule` full) antes de afirmar que algo não existe.

- **`update-rule` não aceita `Rule-DataObject` (verificado, 2026-11-16):** a chamada com `RULE-DATAOBJECT REGIAO` devolveu "rule type 'RULE-DATAOBJECT' is not supported by update-rule", com a lista de tipos suportados. O rótulo do data object não pode ser ajustado por MCP (a alteração tem de ser pela UI ou ficar com o rótulo gerado). Ver `data-object-playbook.md`, seção "Região e Município".

### update-rule: quais rótulos aceitam atualização (experimento de Região, 2026-11-16, LOCAL004)

- **Aceitos e relidos (verificado):** `Rule-Declare-Pages` (`pyLabel` de D_Regiao e D_RegiaoList); `Rule-UI-View` (`pyLabel` e `pxViewMetadata` da view de lista REGIAO); `Rule-Obj-Class` (`pyLabel` de BRC-Core-Data-Regiao).
- **Recusados pelo tipo (verificado, texto exato):** `RULE-DATAOBJECT REGIAO` → "rule type 'RULE-DATAOBJECT' is not supported by update-rule"; `RULE-UI-INSIGHT 2AB9190F-8179-4DC5-9377-AB5E6DE15B2E` → "rule type 'RULE-UI-INSIGHT' is not supported by update-rule". Os tipos suportados são os listados na própria mensagem de erro (inclui Rule-UI-View, Rule-Declare-Pages, Rule-Obj-Class, Rule-Obj-FlowAction, mas não Rule-UI-Insight nem Rule-DataObject).
- **Não atualizado pela chamada (verificado por releitura):** `pyJsonConfig` da view de lista (continua "@L Regiao List"); `pySaveOptionClassLabel` de D_Regiao; `pyModalTitle` do datasource de D_RegiaoList.
- **Não verificado:** página de UI REGIAOPAGE e flow action Create (o experimento parou no erro do Insight, por instrução); se a UI mostra o rótulo ajustado nos pontos acima.

### Aba do Records Manager (landing RecordManager): leitura e tentativa, 2026-11-16, LOCAL004

- **Leitura (verificado):** a landing `RULE-UI-VIEW-LANDINGPAGE BRC-CORE-UIPAGES RECORDMANAGER #20261116T200611.728 GMT` guarda o rótulo de cada aba em `pyContent` (`pyLabel`) e em `pxViewMetadata` (`@L <rótulo>`). Região está "Regiao" e Município está "Municipio", ambas sem acento, enquanto as classes correspondentes têm rótulo com acento ("Região", "Município").
- **Datas (verificado):** a landing tem insKey de 20:06:11 GMT, anterior às classes e às views de Região e Município (21:20 GMT). O insKey é a data de criação da regra; não há data por aba.
- **Tentativa de atualização (verificado, texto exato):** `update-rule` com `RULE-UI-VIEW-LANDINGPAGE` → "rule type 'RULE-UI-VIEW-LANDINGPAGE' is not supported by update-rule". O tipo não está na lista de tipos suportados. Nada foi gravado.
- **Diferença de exibição (não concluído):** o mantenedor vê a aba de Município com acento, mas a landing grava "Municipio". Não há explicação verificada pela leitura do MCP.
- **Não verificado:** se a aba pode ser corrigida pela UI sem regenerar a landing; se o Records Manager usa outra fonte de rótulo em tempo de execução.

### Localização (@L) e rótulo da aba de Município (leitura, 2026-11-16, LOCAL004)

- **Abas da landing:** `pyLabel` em texto puro ("Regiao", "Municipio"); `@L` só em `pxViewMetadata` (`@L Regiao`, `@L Municipio`). Verificado por leitura full.
- **Regra de localização `label pyFieldLabels` (`RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS`, Core_Branch_LOCAL004):** contém rótulos de propriedade (Município → Regiao → "Região"; Estado → País → "País"; Cidade → Estado → "Estado"). Não contém rótulos de aba nem de classe para Região ou Município. Verificado.
- **Tipo `Rule-UI-Localization` em update-rule:** não está na lista de tipos suportados. Verificado pela lista (sem executar).
- **Não verificado:** a resolução de `@L` no runtime e a origem do acento na tela de Município.

### Seção (LOCAL005, 2026-11-16): observações novas

- **`update-rule` de `Rule-Declare-Pages` preenche `pyPostActivityParams`:** a resposta traz `autoFilled` com um item de `pyName` vazio, e a releitura mostra `pyPostActivityParams` = `[{pyName: ""}]` em `D_SecaoList`. Verificado. Não corrigido.
- **`insKey` da landing muda com nova aba:** a landing `RecordManager` ganhou nova versão (`#20261116T215009.667 GMT`) quando Seção foi criada, com a aba "Secao" acrescentada. Antes se assumia que o `insKey` era só a data de criação. Verificado por leitura.
- **Rótulo da aba herdado da criação:** a aba de Seção saiu com "Secao" (sem acento), como Região. Não é possível ajustar a aba pelo MCP (`Rule-UI-View-LandingPage` recusado). Verificado.

### Referência Produto → Seção pelo agente (LOCAL005, 2026-11-16)

- `create-rule` `Rule-Obj-Property` com o formato do modelo Estado → País: gravou e releu igual (`pzEntryCode` `S*NBRC-Core-Data-Secao`). Verificado.
- `update-rule` de view `Rule-UI-View` com `pyContent` replace: payload com `pyContent` precisa começar na região `Fields` (um nível de `pyContent` a mais é recusado pela validação, sem gravar). Verificado.
- Camada `pxViewMetadata` atualizada com o conteúdo, sem segunda atualização (`ObjectReference`, `referenceList` `D_SecaoList`). Verificado por releitura.
- **Não verificado:** formulário e persistência (teste pela UI); necessidade de `Rule-Obj-Association`.

### run-data-page e get-data-view-metadata em D_pzUserStoryList (2026-11-18)

- run-data-page (list) e get-data-view-metadata em `D_pzUserStoryList`: 403 Error_No_Data_View_Access para o operador de Proc:Authors (2026-11-18). Não repetir nem tentar contornar; a permissão é do administrador. Verificado.

### Registrar adicional (US18034, 2026-11-18): achados do authoring

- **Tipo de propriedade não muda depois de criada (verificado):** `update-rule` com `pyStringType` diferente do atual é recusado ("Property Type change not allowed once created") e o valor volta. Para trocar o tipo, é preciso recriar a propriedade com outro nome ou excluir a cópia da branch, o que é decisão da pessoa. Não tentar outra forma.
- **Cópia da BP-17 para a branch (verificado):** `copy-rule` de propriedade ou view de outro ruleset de branch cria a cópia no ruleset da branch indicada, com o mesmo nome. Conferir o ruleset na releitura.
- **Listas em `update-rule` (verificado):** no modo `patch`, cada entrada `{}` é um "não alterar" na posição. Se a quantidade de `{}` não bater com o tamanho atual da lista, o servidor cria entradas vazias (`pxObjClass: Pega-UI-Content`). `{"__delete": true}` dentro de lista é recusado. O caminho que funcionou: `listUpdateMode: replace` com a lista completa, gerada por script a partir da releitura salva, e releitura conferindo a contagem e a ausência de entradas vazias. Para alterar uma única posição, gerar o payload com script (`[{}] * i + [entrada]`) e conferir `pyContent[N]` na resposta.
- **Leitura de regra grande (verificado):** `get-rule` com `detail: full` de view pode passar de 60 KB e é salvo em arquivo. Usar `grep` no arquivo, não ler tudo.
- **Data page para referência (verificado por `list-rules` com `ownership: stack` e `visibility: all-versions`):** a referência precisa de data page de registro único (`D_<B>`) e, para o campo de seleção, da lista (`D_<B>List`). Para Customer existe `D_Customer` (registro único) na Comp, e não existe `D_CustomerList`. Para Account e Card existem só listas. O verificado é que `D_<B>List` não existe para Customer. Se a data page faltar, a camada correta pode ser outra aplicação (por exemplo, a Core). O gate de camada decide: criar na Core exige branch e CR na aplicação Core; a alternativa é seguir sem campo de seleção; a pergunta vai ao mantenedor por AskUserQuestion. Verificado: a referência pode apontar para data page de outro ruleset da pilha, sem criar nada, mas o campo de seleção depende da lista. Não verificado: se o runtime aceita a referência sem lista.
- **Campo de exibição (verificado):** Customer, Account e Card não têm propriedade `Name`. A skill usa `Name` como campo de exibição, então é preciso escolher uma chave (TaxID, AccountId, CardId) com a pessoa.
- **Blueprint como fonte (verificado):** o arquivo `.blueprint` baixado da UI é binário, sem gzip, zlib, bz2 ou lzma, e não é legível aqui. O PDF exportado do Blueprint é legível. O PDF traz aviso de uso restrito ao Pega Platform e pede confirmação de autorização antes de qualquer geração de código; usar só para comparação com regras do Pega, e confirmar com a pessoa antes.
