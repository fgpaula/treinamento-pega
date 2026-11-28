# Playbook: criar data objects (País, Estado, Cidade) no Infinity 26

Versão da plataforma: 26. Origem: teste ponta a ponta LOCAL001 (2026-11), aplicação de teste. Cada passo diz **quem faz**, **como** e **por quê**. Detalhes de limites do MCP: `mcp-authoring-limits.md`. Problemas já resolvidos: `harness/knowledge/INDEX.md` (KI-024 a KI-028).

## Divisão de trabalho (o agente não faz tudo)

| Passo | Quem | Como | Por quê |
|---|---|---|---|
| 0. ChangeRequest e branch | Agente | `create-case` (`PegaAccel-GenAI-ChangeRequest`, contexto da aplicação da branch) e `perform-action` em `pyCaptureChangeRequest` com o `pyBranchID`; antes da primeira escrita, `<APP>_Branch_<ID>` pode estar ausente (nasce na primeira escrita de regra); depois dela, conferir que existe e que a regra caiu nele. Sem `Rule-RuleSet-Branch` pelo agente e sem `D_pxCreateBranchAndAddToTopApplication`. Antes do `create-case`, a preferência de branch da aplicação deve estar limpa (E9 validado em PXC-6) | Toda escrita de regra exige `changeRequestID` (verificado no plugin 0.0.x). No plugin 0.2.2, verificado em 2026-11-16, sessão com o plugin infinity-authoring 0.2.2, perfil isolado (ver mcp-limitations.md, seção "Plugin público 0.2.2"): o schema exige `branchID` e `changeDescription`, sem `changeRequestID`. Decisão D1: o `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring |
| 1. Classe de dados | Agente | `create-rule` `Rule-Obj-Class` sob `BRC-Core-Data`, `pyCreateDedicatedTable = true`, **`pyClassGroupIndicator = NOCLASSGROUP`** (verificado, ver abaixo) | O aviso "save to pr_other" some e a tabela é dedicada (convenção da Core). Sem `pyClassGroupIndicator`, o `create-rule` falha com "Selection of Class Group Indicator is Required" (mcp-limitations, seção 13) |
| 2. Propriedades e class metadata | Agente | `Rule-Obj-Property`; `Rule-ClassMetadata` com ações Add/Edit/Delete e campos primários (modelo: classe de dados já existente da Core) | A metadata é o que a tela de registros usa |
| 2b. **PORTÃO: selecionar a branch e confirmar o cabeçalho** | **Pessoa**, com o agente conferindo | No App Studio, selecionar a branch do ChangeRequest (ex.: `LOCAL002`). Confirmar que o cabeçalho do data object mostra `<APP> [Branch: <ID>]` com o ID exato. Enviar ao agente o texto do cabeçalho ou um print. **O agente só libera os passos 3 e 4 depois dessa confirmação.** | A tela grava no ruleset aberto da sessão. Presença da branch na lista (Records) **não** prova seleção: em 2026-11-15 a lista foi tomada como ativa e o Configure source falhou (KI-029, reincidência) |
| 3. **Adoção como data object** | **Pessoa** | Data Designer, **+**, **Data Types** (marque *View all* se preciso), marcar **só a classe** (nunca a `History-...`), OK | Registro é uma regra que o `create-rule` não lista; o assistente do Data Designer é o caminho documentado |
| 4. **Configure source** | **Pessoa** | Aba Records do data object, **Configure source**, *Local data storage* | Gera o padrão exato que a plataforma espera; montar à mão tem equivalência não provada |
| 5. Ler o que a plataforma gerou | Agente | `get-rule` somente leitura | Evita duplicar (`D_<Nome>`, `D_<Nome>List`, ação `Create`, report `DataTableEditorReport`, bindings, classe de histórico) |
| 6. Regras de apoio | Agente | data pages com parâmetro (nomes próprios), Validate, When, Activity de exceção | Dependem das data pages geradas |
| 7. Testes | Agente + pessoa | PegaUnit onde o tipo é suportado; manual no resto | PegaUnit **não** cobre Validate, classes, propriedades nem ações |

## Portão antes de qualquer passo manual ou authoring (tudo na branch)

- **Regra do mantenedor (2026-11-16):** toda escrita de regra vai só em ruleset de branch (`<APP>_Branch_<ID>`). Escrita em ruleset base nunca é autorizada ao agente, nem com "sim" genérico.
- Antes de adotar, configurar a fonte ou criar regra, o agente lê `pyVersionSecure` de cada versão de ruleset da pilha que não é de branch (Core 01-01-01, Core 01-01-02, BRC 01-01-01), pela skill `pega-preflight`, passo 4a.
- **Leitura de 2026-11-15 e 2026-11-16:** as três estão com `pyVersionSecure` = `false` (abertas). Fato.
- **Versão base aberta não bloqueia** authoring em branch. Registrar no relatório.
- **Qualquer destino base bloqueia.** Se uma escrita cair em base, o agente **para**, informa o ruleset e a versão exatos e diz o que a pessoa apaga pela UI.
- O agente **não** trava nem destrava ruleset. Trava é decisão humana (nível C).
- **Gate de branch:** antes da primeira escrita, confere CR em Open-Authoring, `pyBranchID` e branch anexada à aplicação; ruleset `<APP>_Branch_<ID>` ausente é aceito (nasce na primeira escrita). Depois da primeira escrita, confere que o ruleset existe e que a regra caiu nele; se caiu em base, para.

## Valor de `pyClassGroupIndicator` para classe de dados (verificado em 2026-11-16)

- **Valor:** `NOCLASSGROUP`. Fonte: `get-rule` full das classes de produto da Core, com `pyCreateDedicatedTable` = `true`:
  - `RULE-OBJ-CLASS BRC-CORE-DATA-ACCOUNT` (ruleSet `Core`): `pyClassGroupIndicator` = `NOCLASSGROUP`, `pyClassGroup` = `BRC-Core-Data-Account` (automático), `pyCreateDedicatedTable` = `true`, `pyDerivesFrom` = `BRC-Core-Data`.
  - `RULE-OBJ-CLASS BRC-CORE-DATA-CARD` (ruleSet `Core`): `pyClassGroupIndicator` = `NOCLASSGROUP`, `pyClassGroup` = `BRC-Core-Data-Card` (automático), `pyCreateDedicatedTable` = `true`, `pyDerivesFrom` = `BRC-Core-Data`.
- **Receita do agente interno** (`context/internal-agent-data-object-recipe.md`): não define o valor. Não encontrei `pyClassGroupIndicator` nem `NOCLASSGROUP` nela.
- **`pzCreateDataObject`:** o valor usado por essa activity não foi lido. Não verificado.
- **Teste:** `create-rule` de `BRC-Core-Data-Pais` em LOCAL003 com `pyClassGroupIndicator` = `NOCLASSGROUP` foi criado (ver `mcp-limitations.md`, seção 14). O campo é obrigatório.

## Verificação após cada `create-rule` de propriedade (Localization no ruleset base)

- **Achado (KI-029, 2026-11-15):** a regra `label pyFieldLabels` (`@baseclass`) do ruleset `Core` 01-01-02 está com a chave `#20261113T201721.609 GMT`. Esse horário é o da criação da propriedade `Name` de `BRC-Core-Data-Pais` na `LOCAL001` (164 ms de diferença).
- **Hipótese não verificada:** a criação de propriedade atualiza essa regra da base como efeito colateral automático. Não há prova de origem na leitura.
- **Passo obrigatório:** depois de **cada** `create-rule` de `Rule-Obj-Property`, ler a chave de `label pyFieldLabels` em `Core 01-01-02` (`get-rule`, com a chave `RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS`). Comparar com `20261113T201721.609 GMT`.
- **Se mudou:** avisar a pessoa em uma linha e registrar no KI-029, com a chave nova e a propriedade criada. **Não** apagar nem alterar essa regra; isso é decisão humana.
- **Se não mudou:** seguir, sem registro.

## Antes de QUALQUER passo manual na tela: confirmar a branch ativa (risco de escrita na base)

- **Risco:** se a sessão do App Studio não tem a branch do ChangeRequest selecionada (a preferência de branch do operador vem desativada por padrão), os passos manuais (adotar, Configure source, criar registros) podem gravar no **ruleset aberto da base** (ex.: `Core:01-01-02`) e não na branch. Isso viola a regra "nunca escrever na base" e foge do ChangeRequest.
- **Sintoma quando falha (exemplo verificado na Core):** "Class <X> is defined in ruleset Core_Branch_<ID> which is not among the prerequisites for ruleset version Core:01-01-02" e "Unable to get flow page pzConnectToDataSource" (KI-029).
- **Como evitar:** (1) antes do passo manual, a pessoa confirma no seletor de branch da barra superior que a branch do ChangeRequest está selecionada e que o cabeçalho do data object mostra `<APP> [Branch: <ID>]`; (2) o agente, depois de cada passo manual, **lê as regras geradas e confere o ruleset** (`<APP>_Branch_<ID>`), e audita por leitura se alguma regra nova apareceu em versão de ruleset fora da branch; (3) o roteiro entregue à pessoa começa **sempre** pela seleção da branch.
- **Portão (passo 2b), obrigatório:** o agente não libera adotar nem Configure source até a pessoa confirmar o cabeçalho `<APP> [Branch: <ID>]` com o ID exato da branch (texto ou print). Estar na lista de branches não conta como seleção. Se a confirmação não vier, o agente para e não dá o passo manual.
- **Por quê:** a tela decide onde gravar pelo contexto da sessão, não pelo ChangeRequest. O MCP só garante o ChangeRequest nas escritas dele.
- **Auditoria da regra de aplicação (2026-11-13, somente leitura):** `RULE-APPLICATION CORE 01.01.01` não lista País nem Estado. Campo `pyDataClassOfApp` = `BRC-Core-Data` (a data class da aplicação). `pyDataTypeAssociationChangeTime` = `20260914T155048.624 GMT`, anterior às adoções de hoje (não mudou). `pyBranchList` = `LOCAL001`. Os rulesets `Core 01-01-01` e `Core 01-01-02` têm `pyVersionSecure` = `false`, sem senha de versão e `pyRuleAvailable` = `Yes`: estão **abertos**, não bloqueados. **Conclusão:** a adoção como data object **não gravou** na regra de aplicação. Limite: a leitura não mostra `pxUpdateDateTime` da aplicação; a evidência é o carimbo de associação de data types e a ausência de País e Estado na regra.
- **Contorno pelo MCP: não existe.** Nenhuma ferramenta do MCP seleciona a branch da sessão de App Studio. `set-application-alias` e `switch-application-context` só roteiam a aplicação. O agente não cria `Rule-RuleSet-Branch` (skill `rules-rule-ruleset-branch`). A seleção é sempre manual, na tela.

## Rulesets da base: o que a documentação recomenda e o que o harness recomenda

**Documentado (Pega Academy; versões e idade variam, conferir na versão da plataforma):**
- Travar (lock) as **versões antigas** de um ruleset é boa prática, e travar todas menos a mais alta também.
- No desenvolvimento em equipe, a branch passa por revisão, verificação de conflitos e PegaUnit, e é **mesclada em uma nova versão que já nasce travada** ("Create new version and Lock target after merge").
- Há um estágio de maturidade em que os rulesets **sem branch** ficam sempre travados e todo o trabalho vai por branch. No início do desenvolvimento, versões abertas são aceitas ("necessárias e desejáveis").
- A proteção por senha da versão (aba Security / "lock and roll") impede qualquer usuário de adicionar ou alterar regras da versão.
- Um fórum (conteúdo da comunidade, não oficial) recomenda que a aplicação de produção tenha todos os rulesets travados, com o desenvolvimento numa aplicação separada.
- **Não encontrei** documentação que diga "sempre travar a base e exigir branch" como regra universal; o texto trata isso como um estágio de maturidade para equipes que compartilham o sistema de registro.

**Recomendação do harness (derivada, não citada da Pega):**
- Em ambiente **compartilhado** ou com mais de uma pessoa: travar as versões dos rulesets sem branch (`Core`, `BRC`) e exigir trabalho em branch. Assim, esquecer de selecionar a branch no App Studio **falha** em vez de gravar na base em silêncio (KI-029).
- Em sandbox de uma pessoa só: opcional; a proteção passa a ser a seleção manual da branch, confirmada no cabeçalho `<APP> [Branch: <ID>]` e conferida pelo agente.
- Efeito colateral a planejar: com a base travada, o merge precisa de uma nova versão (o administrador cria ou o merge usa "criar nova versão e travar o alvo"). Isso é decisão e ação **humana** (nível C); o agente nunca faz merge nem altera o bloqueio.
- Estado observado no ambiente de teste: `Core 01-01-01` e `Core 01-01-02` abertos, sem senha (`pyVersionSecure = false`).

## Chave e nome (decisão que mais custou tempo)

- Adotar o **modelo nativo**: identificador **gerado pela plataforma** (`pyAutogeneratedKey = true`). `Name` é a chave técnica oculta; o **nome legível fica em `Label` (`pyLabel`)**. O rótulo "Key (autogenerated)" é normal.
- Relações por **data reference** (Estado guarda o pai País; Cidade guarda o pai Estado). Não use chave composta com nomes.
- Unicidade do nome dentro do pai por **Validate** (o banco não garante), e o PegaUnit não testa Validate, então vira teste manual.
- **Por quê:** a chave de negócio que tentamos primeiro brigava com o padrão da plataforma (o editor de registros nem mostra `Name`), não permite renomear sem quebrar os filhos, e a tabela, depois de provisionada, não aceita mudar a chave.
- **Referência a outro data object: a Core não tem modelo.** Lidas as propriedades de `BRC-Core-Data-Account` (`AccountId`), `BRC-Core-Data-Card` (`CardId`) e `BRC-Core-Data-CreditProfile` (`ProfileId`): todas escalares, `pyStringType` = `Identifier`, `pzEntryCode` = `sIN`, `pyIsReference` = `false`, sem `pyPageClass`. Nenhuma classe da Core referencia outro data object. Por isso o padrão de referência de Estado e Cidade deve ser o **gerado pelo Data Designer** (campo Reference, criado pela pessoa), e não copiado da Core. Conferir por leitura a propriedade gerada (`pyPropertyMode`, `pyPageClass`, `pyIsReference`, `pzEntryCode`) antes de qualquer regra que dependa dela.
- **Padrão gerado pelo Data Designer para referência (Estado → País, 2026-11-13):** propriedade Page com `pyIsReference` = `true`, `pzEntryCode` = `S!NBRC-Core-Data-Pais` (`!` = referência, sem cópia), `pyDataObject` = `D_País`, `pyDataRetrievalType` = `AUTOMATIC`, `pyDOParamList` com o parâmetro da data page = `.Pais.Name` (a chave do pai), e `pyDefaultExpression` que atualiza o parâmetro quando o campo muda. Uma página embutida (`S*`, `pyIsReference` = `false`) copia o pai para dentro do registro: não usar. Cidade deve seguir o mesmo padrão, com a chave de Estado (`pyGUID`).
- **Association e report definition (pesquisa 2026-11-13, somente leitura).** (1) O tipo `Rule-Obj-Association` existe: o Data Designer gerou `Pais` (`RULE-OBJ-ASSOCIATION BRC-CORE-DATA-ESTADO PAIS`, `pyCategory` = `Simple`, `pyDescription` = "Association created for data reference") junto com o campo de referência. O catálogo tem exemplos de join por association dentro de Report Definition (`Association Join (pyAssociations) — explicit row`; `rules-rule-obj-report-definition`), mas nenhuma skill de criação de `Rule-Obj-Association` com payload. O schema do `create-rule` não lista tipos. (2) A Core não tem modelo: não há association além da gerada na branch, e as Report Definitions da Core são só o `DataTableEditorReport` gerado por classe, sem join. (3) Substituir as consultas por data page e reduzir as Activities de exclusão: **não**. A association é um join declarativo e reutilizável, mas não cria bloqueio de exclusão: Pega não tem integridade referencial na exclusão. A veto de exclusão continua sendo a opção do save plan (Activity). A association pode trocar a data page parametrizada por uma data page de relatório, mas a unicidade continua precisando de Declare Expression ou Validate, porque Validate não lê data page. Ganho líquido de regras: zero. Custo: mirroring em duas camadas e LEFT OUTER removido se não for referenciado. Recomendação: manter o plano; a association gerada fica como relação de referência, sem regra extra.
- **O que as skills de runtime dizem (lido em 2026-11-15, `methodology-case-data-modeling` e `rules-rule-obj-class`):** Key Parts formam o `pzInsKey` e, no Data Designer, aparecem como **Identifier**, com padrão `pyGUID` (ligado). Com o Identifier desligado, o arquiteto escolhe uma propriedade de negócio, e registros com o mesmo valor são atualizados em vez de duplicados. A skill diz que isso serve a casos de alinhamento com um sistema de registro ou de deduplicação por chave real. A definição deve ser feita **antes de produção**; mudar depois reestrutura o `pzInsKey`. `pyKeyDefList` vazio é cosmético. Fato. Nenhuma das duas skills proíbe chave própria nem obriga `pyGUID`.
- **Hipótese não verificada:** a chave definida por `update-rule` em `pyKeyDefList`, fora do Data Designer, pode ser a causa de a referência para País não ter ficado mapeada a coluna. Teste previsto: experimento E6 em `harness/ROADMAP.md`.
- **Não defina `pyKeyDefList` no modelo nativo.** Deixe a adoção gerar `pyGUID`. Estado e Cidade foram criados assim (`pyKeyDefList` = `pyGUID`, rótulo "ID").
- **Aprendizado (com como e por quê):** `BRC-Core-Data-Pais` foi criada com chave `Name` porque definimos `pyKeyDefList` antes da adoção. Essa chave divergiu do padrão das demais classes (que usam `pyGUID`) e não pode mais ser trocada, porque a tabela de País já foi provisionada. Regra daqui em diante: classe por regra sem `pyKeyDefList`; adoção gera a chave; metadata e primary field depois.

## Camada de manutenção (passos manuais)

Decisão de 2026-11-15, desenho 1 (`harness/ROADMAP.md`, seção "Decisão"). Esta seção vale depois da criação do modelo (classe, propriedades, adoção e Configure source). Estado: **aguardando relato do operador** para os passos da seção b.

**a) O que o MCP faz**
- Cria a view de lista: `Rule-UI-View`, `pxViewType` `casetypelist`, template `ListView`, `referenceList` = `D_<X>List` e `caseTypeReference` = `BRC-Core-Data-<X>` (exemplo verificado: `Pais`, chave `RULE-UI-VIEW BRC-CORE-UIPAGES PAIS #20261115T132516.585 GMT`, em `Core_Branch_LOCAL002`).
- `create-rule` avisou que `pyJsonConfig` e `pyLocalizationReference` não estão no schema da regra (aviso, não erro).
- **Fato verificado em tela (2026-11-15):** a view de lista criada pelo MCP (`Rule-UI-View`, `casetypelist`, caso `Pais`) **não aparece** em UX > Other Views > List do data object. A criada pela UI (`Lista de Estados`) **aparece**. **Causa não determinada.** A diferença lida entre as duas regras está em `ROADMAP.md`, pendência (ii).

**b) O que fica manual (aguardando relato do operador)**
- **Lista visível no objeto (UX > Other Views > List):** passo manual. Relato do operador: abrir o objeto, UX, Other Views, List, Create. A view criada pelo MCP não aparece nessa tela; a criada pela UI aparece (fato verificado em tela, 2026-11-15). Causa não determinada. Passos detalhados: `aguardando relato do operador`.
- **Insight** (`Rule-UI-Insight`, `pyInsightType` RAW_TABLE, `className` = `BRC-Core-Data-<X>`, fonte `D_<X>List`). O MCP não cria esse tipo. Passos: `aguardando relato do operador`.
- **Página `<X>Page`** (`Rule-UI-View`, template `OneColumnPage`, região com o Insight). Passos: `aguardando relato do operador`.
- **Aba no RecordManager** (`Rule-UI-View-LandingPage`, `TabbedPage`, item `DeferLoad` com `pyRuleName` = `<X>Page`). Passos: `aguardando relato do operador`.
- **Fonte para esta seção:** a única fonte registrada é o fórum da Pega (conteúdo da comunidade, **não oficial**), citada em "Documentação oficial consultada" abaixo. Ela trata do assistente de adoção do Data Designer e **não cobre** Insight, página nem aba. Nada desta seção está confirmado pela documentação oficial.

**c) Verificação depois de cada passo manual**
1. A aba aparece no RecordManager (tela, conferida pela pessoa).
2. As regras novas estão em `<APP>_Branch_<ID>` (leitura com `get-rule` ou em *Records > Branches > <branch>*). A presença na lista não prova seleção; a prova é o cabeçalho `<APP> [Branch: <ID>]` (KI-029).
3. Nada novo em `Core` nem em `BRC` (leitura de busca por `<X>` e por `BRC-Core-Data-<X>` em todas as versões de ruleset da pilha).
4. A chave de Localization `label pyFieldLabels` em `Core 01-01-02` continua `#20261113T201721.609 GMT` (seção "Verificação após cada create-rule de propriedade").

## Adoção pelo atalho "show/hide" (relato do operador, 2026-11-16)

- **Relato (mantenedor, não reproduzido pelo agente):** selecionou a branch LOCAL003 na preferência de branch (Branch development ligado, aplicação BRC Core) e adotou País e Estado pelo atalho "show/hide" do Data Designer, **não** pelo caminho "+ > Data Types" do passo 3. O cabeçalho `Core [Branch: LOCAL003]` será confirmado por ele. **Status:** relato, não verificado em tela pelo agente.
- **Diferença em relação ao playbook:** o passo 3 manda "+ > Data Types", marcando só a classe. O atalho "show/hide" não está registrado como procedimento verificado. Não sei se gera o mesmo registro de adoção.
- **Verificado por leitura (`list-rules` branch-only LOCAL003, Rule-Obj-Class, 2026-11-16):** 4 regras, todas em `Core_Branch_LOCAL003`: `BRC-Core-Data-Pais`, `BRC-Core-Data-Estado`, `History-BRC-Core-Data-Pais` e `History-BRC-Core-Data-Estado`. A adoção não criou outra classe na branch.
- **Verificado por leitura (mesma data):** `list-rules` por `Rule-Obj-Property`, `Rule-Declare-Pages`, `Rule-UI-View` e `Rule-Obj-Association` na branch LOCAL003 retornaram vazio (`NO_VISIBLE_RULES`). **Limitação:** a listagem pode não cobrir esses tipos; não confirmei por outra via.
- **Verificado por busca:** nenhuma data page `D_Pais` ou `D_Estado` (`D_Pais` e `D_Estado`, todas as aplicações). Nenhuma `Data-Admin-DB-Table` para `BRC-CORE-DATA-PAIS` (`get-rule` retornou "not found"). Só as `History-` têm tabela registrada (`Data-Admin-DB-Table`, `HISTORY-BRC-CORE-DATA-PAIS` e `-ESTADO`).
- **Verificado por leitura:** `RULE-OBJ-CLASS BRC-CORE-DATA-PAIS` continua com `pyKeyDefList` = só `Embed-ClassKeys` (sem chave). `pyClassGroupIndicator` = NOCLASSGROUP, `pyCreateDedicatedTable` = true, `pyRuleSet` = `Core_Branch_LOCAL003`.
- **Não verificado:** se alguma `History-` foi adotada como Rule-DataObject. A busca por nome não lista instâncias de Rule-DataObject; `list-rules` não tem o tipo como listável. Não confirmado.
- **Não verificado:** se a regra caiu fora de `Core_Branch_LOCAL003` por outro caminho. A listagem da branch não mostra regra fora dela, mas não há listagem por ruleset base.
- **Ainda não definido (por leitura):** data pages de País e Estado; fonte de dados (`Data-Admin-DB-Table` / Configure source) de País e Estado; propriedades de País e Estado; class metadata; referência Estado → País. Configure source não foi feito (sem tabela).
- **Preferência de branch:** a Core está com `pyBranch` = LOCAL003 e `pyBranchDevToggle` = true (ligada, feita pelo operador). Para o próximo CR, a regra do passo 2e (preferência limpa antes de `create-case`) vale de novo.

## Configure source de País (relato do operador, 2026-11-16)

- **Relato (mantenedor, não reproduzido pelo agente):** com Branch development ligado em LOCAL003, o data object País mostra `RULESET Core [Branch: LOCAL003]` e o selo DEVELOPMENT na barra. Adotou País pelo atalho show/hide e fez **Configure source > Local data storage** na aba Records. Não salvou fora do fluxo. O agente não repete passos de tela.
- **Relato, não verificado em tela pelo agente:** a adoção pelo show/hide também adotou **Estado** (ver bloco de leitura abaixo). O relato menciona só País.

## Verificado por leitura (2026-11-16, após o relato de Configure source)

- **Regras novas na branch LOCAL003** (`list-rules` branch-only, todos os tipos aceitos pela ferramenta; a busca por `Pais` como complemento). Todas em `Core_Branch_LOCAL003`, versão `01-01-01`:
  - `Rule-Declare-Pages` `D_País` (`D_PAÍS`, `pyClassName` = BRC-Core-Data-Pais, `pyPageType` = savable, `pyType` = loadonly). Fonte: Local data storage (`ObjOpen`, `pxCallObjOpen`, com `pyGUID`). Três save options: `dbDelete`, `simplepatch`, `simplesave`.
  - `Rule-Declare-Pages` `D_PaísList` (`D_PAÍSLIST`, `pyClassName` = BRC-Core-Data-Pais).
  - `Rule-ClassMetadata` `BRC-Core-Data-Pais`: `pyListDataPage` = `D_PaísList`, `pyLookUpDataPage` = `D_País`, `pySavableDataPage` = `D_País`; chave de parâmetro `pyGUID`.
  - `Rule-DataObject` `País` (`RULE-DATAOBJECT PAÍS #20261116T164150.333 GMT`, `pyClassName` = BRC-Core-Data-Pais).
  - `Rule-DataObject` `Estado` (`RULE-DATAOBJECT ESTADO #20261116T164150.060 GMT`, `pyClassName` = BRC-Core-Data-Estado). **Não estava no relato.**
  - `Data-Admin-DB-Table` `BRC-CORE-DATA-PAIS`: `pyTableName` = `pr_brc_core_data_pais_98393`, `pyDatabaseName` = `CustomerData`, `pyRuleSetName` = `Core_Branch_LOCAL003`. **Colunas: não verificadas** (a regra não as lista). **Chave:** `pyGUID`, pelo `D_País` (`pyAltKeyStorageField`) e pelo `Rule-ClassMetadata` (`pyGUID`).
- **Não encontrado nesta leitura:** `Rule-Obj-Property` (lista vazia na branch), `Rule-UI-View`, `Rule-UI-Insight`, `Rule-UI-View-LandingPage` (todas vazias, `NO_VISIBLE_RULES`). `Data-Admin-DB-Table` com `list-rules` retornou BACKEND_FAILURE; a tabela foi lida por `get-rule` e busca.
- **Estado:** `Rule-DataObject` existe; não há `Data-Admin-DB-Table`, `D_Estado`, `Rule-ClassMetadata` nem propriedades para Estado na branch. Configure source de Estado não foi feito.
- **Nenhuma regra fora de `Core_Branch_LOCAL003`** na listagem da branch. Não há listagem por ruleset base, então a checagem de base (Core 01-01-01, 01-01-02 e BRC 01-01-01) fica como limitação.

## Ainda não definido (por leitura)

- **País:** nenhuma propriedade (`Rule-Obj-Property` vazio). Não há campo "Name" nem outro. `pyKeyDefList` sem chave (chave `pyGUID` nas regras de dados). Não há referência de Estado.
- **Estado:** data page, tabela, Configure source, propriedades, class metadata e referência para País. Nada disso existe ainda.

## Falta para o marco 1

1. Definir e criar as propriedades de País (inclusive `Name` ou o equivalente, se for decidido). Sim por caso.
2. Adoção de Estado: já existe como `Rule-DataObject` (não foi relatado). Confirmar com o operador se a adoção de Estado foi feita pelo mesmo atalho e se o cabeçalho `Core [Branch: LOCAL003]` aparece nela.
3. Configure source de Estado (Local data storage, aba Records).
4. Propriedades e class metadata de Estado.
5. Referência Estado → País (Data Designer). Não verificado qual parâmetro é gerado com `pyGUID` (ver passo U5 em `mcp-limitations.md`, seção 15).
6. Teste de gravação de Estado com País (grade de Records) e verificação em Settings → Database information.

## Propriedades Name e Sigla (verificado por leitura, 2026-11-16)

- **Criadas (MCP, `create-rule` `Rule-Obj-Property`, branch LOCAL003, uma chamada por propriedade):**
  - `BRC-Core-Data-Pais.Name` (texto, `pyMaxLength` 256, `pzEntryCode` sTN256): `RULE-OBJ-PROPERTY BRC-CORE-DATA-PAIS NAME #20261116T165252.187 GMT`, em `Core_Branch_LOCAL003` 01-01-01.
  - `BRC-Core-Data-Estado.Name` (texto, sTN256): `RULE-OBJ-PROPERTY BRC-CORE-DATA-ESTADO NAME #20261116T165302.953 GMT`, em `Core_Branch_LOCAL003` 01-01-01.
  - `BRC-Core-Data-Estado.Sigla` (texto, sTN256): `RULE-OBJ-PROPERTY BRC-CORE-DATA-ESTADO SIGLA #20261116T165309.766 GMT`, em `Core_Branch_LOCAL003` 01-01-01.
- **Tamanho:** o pedido dizia "texto" sem tamanho. Usei 256 (padrão de texto). Sigla de estado costuma ter 2 caracteres. **Não verificado** se 256 é o desejado; ajustar se a decisão for outra.
- **Localization (`label pyFieldLabels`):** a leitura de `Rule-UI-Localization` encontrou uma **nova instância na branch**: `RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS #20261116T165252.256 GMT`, `pyRuleSet` = `Core_Branch_LOCAL003`, versão 01-01-01, criada 69 ms depois da propriedade País.Name. Seu `pxLocaleJson` tem `BRC-Core-Data-Pais.Name` e, na leitura posterior, `BRC-Core-Data-Estado.Name` e `Sigla`. **Fato:** o efeito colateral caiu na branch, não na base.
- **Base:** a instância de Localization em `Core 01-01-02` continua `#20261113T201721.609 GMT` (mesma chave do KI-029), com `pyRuleSet` = `Core`. Não mudou. A checagem da hipótese do KI-029 agora diz: **a base não recebeu nova instância** nesta rodada. Core 01-01-01 e BRC 01-01-01 não foram checados contra essa chave (a busca por `pyFieldLabels` cobre todas as versões e só achou a instância da branch e a 20261113).
- **Tabela:** `Data-Admin-DB-Table` `BRC-CORE-DATA-PAIS` (`pr_brc_core_data_pais_98393`) e `BRC-CORE-DATA-ESTADO` (`pr_brc_core_data_estado_c404d`, relatado pelo operador e lido): a regra da tabela **não lista colunas**. Não dá para ver pela regra se `Name` ou `Sigla` virou coluna. Relato do operador (antes das propriedades): a grade do Estado mostrava GUID, Label e Work Queue.
- **Não verificado:** se a tabela ganhou a coluna `Name`/`Sigla` (só se vê pela grade de Records ou por Settings → Database information).

## Grade de Records e colunas (relato do operador e verificado por leitura, 2026-11-16)

- **Relato (mantenedor, não verificado pelo agente):** o Visual data model de País lista 16 campos, incluindo "Nome" (Text single line, a propriedade `Name` criada por MCP). A aba Records de País mostra só Label, Work Queue e Delete, sem Name. O registro "Brasil" foi gravado em Label. **Hipótese do relato (não verificada):** a grade usa uma report definition com colunas fixas definidas na adoção.
- **Verificado por leitura (`get-rule` full, branch LOCAL003):**
  - `RULE-OBJ-REPORT-DEFINITION BRC-CORE-DATA-PAIS DATATABLEEDITORREPORT #20261116T164546.029 GMT` (criada em 16:45:46, `Core_Branch_LOCAL003` 01-01-01). `pyListFields` com 14 campos: `.pyGUID` (ID, ordenação 1), `.pxApplicationLabel`, `.pxCommitDateTime`, `.pxCreateDateTime`, `.pxCreateOperator`, `.pxCreateOpName`, `.pxCreateSystemID`, `.pyLabel`, `.pxSaveDateTime`, `.pxUpdateOperator`, `.pxUpdateOpName`, `.pxUpdateSystemID`, `.pxUpdateDateTime`, `.pyRouteToWorkbasket`. **Sem `.Name`.** Em `pyUIFields`, `.pyGUID` com `pyHide` = true; `.pyLabel` e `.pyRouteToWorkbasket` com `pyHide` = false (visíveis). Isto bate com a grade relatada (Label, Work Queue).
  - `RULE-OBJ-REPORT-DEFINITION BRC-CORE-DATA-ESTADO DATATABLEEDITORREPORT #20261116T165151.833 GMT` (criada em 16:51:51): mesma lista de 14 campos, **sem `.Name` nem `.Sigla`**. Aqui `.pyGUID` com `pyHide` = false (visível). Bate com a grade relatada de Estado (GUID, Label, Work Queue).
  - **Ambas foram criadas antes das propriedades `Name` (16:52:52 e 16:53:02) e `Sigla` (16:53:09).** Não foram regeneradas depois.
- **De onde vêm as colunas (lido):** `pyLabel` (`@baseclass`, `pyColumnInclusion` = `Required`); `pyGUID` (`@baseclass`, `pyColumnInclusion` vazio, o relatório a inclui e a oculta); `pyRouteToWorkbasket` (`@baseclass`, Pega-Survey, `pyColumnInclusion` vazio; o relatório a inclui e a mostra). A propriedade `Name` criada por nós **não tem** `pyColumnInclusion`.
- **Registro na harness sobre o tema (pesquisa de 2026-11-16):**
  - `specs/001-paises-estados-cidades/status.md`, linha ~52: "`DataTableEditorReport` de Estado ... **não contém** coluna `Pais` em `pyListFields` nem em `pyUIFields`. O relatório não foi regenerado com a propriedade."
  - `specs/001-paises-estados-cidades/status.md`, linha ~166: `D_PaísList` tem fonte ReportDefinition (`DataTableEditorReport`).
  - `specs/001-paises-estados-cidades/status.md`, linha ~267: "Primary field: Estado não tem `pyPrimaryFields`. O plano prevê `pyLabel`."
  - `data-object-playbook.md`, passo 5: "report `DataTableEditorReport`" listado como gerado pela plataforma.
  - `harness/knowledge/issues/KI-027-chave-gerada-name-e-label.md`: o nome legível fica em `Label`.
  - **Não registrado:** procedimento de colunas da grade; `pyColumnInclusion`; como o Visual data model escolhe campos; se a regeneração do relatório (outro Configure source) inclui propriedades novas.
- **O que a leitura sugere:** a grade usa o relatório gerado na adoção/Configure source, com colunas fixas. A propriedade `Name` criada depois não entra no relatório. Isso explica o relato. **Não concluído:** se `pyColumnInclusion` na propriedade faria a coluna entrar na geração, e se há outro caminho (editar o relatório ou regenerar).
- **Não dá para concluir por ferramenta:** (a) se a grade mostra só colunas do relatório (o relato indica, não está verificado em tela); (b) se "Nome" do Visual data model vem da propriedade e não do relatório; (c) como adicionar `Name` à grade sem regenerar; (d) se o `Label` e o "Brasil" gravado em Label são pelo mesmo motivo.

## Campo Teste pela UI e relatório da grade (relato do operador e verificado por leitura, 2026-11-16)

- **Relato (mantenedor, não verificado pelo agente):** em País, criou o campo **Teste** pela UI (Data Model > + Add Field). A coluna **Teste** apareceu na grade de Records. `Name` (criada por MCP às 16:52) continua sem coluna. O registro "Brasil" aparece na grade.
- **Verificado por leitura (branch LOCAL003, contexto Core):**
  - `RULE-OBJ-PROPERTY BRC-CORE-DATA-PAIS TESTE #20261116T170343.573 GMT` (17:03:43), `Core_Branch_LOCAL003` 01-01-01. `pzEntryCode` sTN256, `pyMaxLength` 256, `pyStreamName` pxTextInput, `pyStringType` Text, `pyPropertyMode` String, `pyLabel` Teste, `pyDescription` vazio.
  - `RULE-OBJ-PROPERTY BRC-CORE-DATA-PAIS NAME #20261116T165252.187 GMT` (16:52:52), mesma ruleset e versão. `pzEntryCode` sTN256, `pyMaxLength` 256, `pyStreamName` pxTextInput, `pyStringType` Text, `pyPropertyMode` String, `pyLabel` Nome, `pyDescription` "Nome do país.".
  - **Diferenças entre Teste e Name (lidas):**
    - `pyDescription`: vazio em Teste; "Nome do país." em Name.
    - `pyLabel`: Teste / Nome.
    - `pyColumnInclusion`: presente e vazio em Teste; **ausente** em Name.
    - `pyAdvancedPropType`, `pyDataRetrievalType` (MANUAL), `pyIsNonTransient` (true): **ausentes** em Teste; presentes em Name.
    - `pyUseForLocalization`: "false" em Teste; vazio em Name.
    - `pyEnableAIAssistance`, `pyConfidenceThreshold`, `pyPredictionFieldName`, `pySourceProperty`, `pyPagesAndClasses`: presentes (vazios) em Teste; ausentes em Name.
    - Iguais: ruleset `Core_Branch_LOCAL003`, versão 01-01-01, `pxUpdateOperator` operador, `pyMaxLength` 256, `pzEntryCode` sTN256, `pyStreamName` pxTextInput, `pyStringType` Text, `pyReflectStatus` true.
  - **Relatório `DataTableEditorReport` de País** (`RULE-OBJ-REPORT-DEFINITION BRC-CORE-DATA-PAIS DATATABLEEDITORREPORT #20261116T164546.029 GMT`): **a mesma chave** (não houve nova versão), mas o conteúdo mudou: `pyListFields` passou de 14 para **15** (`.Teste`, "Teste", `pySortOrder` 99999), `pyUIFields` com `.Teste` ("Teste", `pyHide` = false), `pyChart.pyResults` com 15 itens. `pzChecksum` mudou de `1288083455` para `-467640501`; `pzIndexCount` de 33 para 35; o nome da classe Java traz `170344.129`. **Conclusão:** o relatório foi **alterado no lugar** às 17:03:44, sem nova chave.
  - **`Name` continua fora do relatório** (`pyListFields` e `pyUIFields` sem `.Name`).
  - **Localization** (`RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS`): a instância mais nova continua `#20261116T165252.256 GMT` (16:52:52, branch). Nenhuma instância após 17:00.
- **Outras regras novas ou alteradas desde 17:00 na branch LOCAL003 (list-rules):** além de `Teste` e da edição do relatório, **nenhuma**. Todas as demais chaves listadas têm timestamps anteriores a 17:00 (classes, History-, ClassMetadata, D_País, D_PaísList, D_Estado, D_EstadoList, DataObject, Name, Sigla, relatório de Estado). Todas em `Core_Branch_LOCAL003`. Nada fora da branch.
- **Não verificado:**
  - `Data-Admin-DB-Table` (listagem falha por `list-rules`); se a tabela ganhou a coluna `Teste` ou `Name`.
  - Rule-UI-* (View, Insight, LandingPage): vazios.
  - Rulesets base (Core 01-01-01, 01-01-02, BRC 01-01-01): sem listagem por ruleset.
  - Se a UI regenera o relatório a partir das propriedades ou só acrescenta o campo; e por que `Name` (criada por MCP) não entra.
- **Pode `create-rule` / `update-rule` tocar Rule-Obj-Report-Definition?** Não executado. O skill `rules-rule-obj-report-definition` existe e descreve payloads de criação e atualização (com regras de `pyUI` e `pyContent` espelhados). O schema de `create-rule` diz "ruleType: o pxObjClass do tipo (ex.: Rule-Obj-Property)", sem lista de tipos. Atenção ao nome exato: `Rule-Obj-Report-Definition` (com hífen). **Não verificado** se o servidor aceita criar ou alterar esse tipo pelo MCP.

## Tentativa de incluir Name na grade por update-rule (2026-11-16, escrita autorizada uma vez, **erro**)

- **Objetivo:** acrescentar `.Name` a `pyContent.pyFields.pyListFields` e `pyUI.pyBody.pyUIFields` do `DataTableEditorReport` de País (`RULE-OBJ-REPORT-DEFINITION BRC-CORE-DATA-PAIS DATATABLEEDITORREPORT #20261116T164546.029 GMT`), copiando a estrutura de `.Teste`.
- **Snapshot salvo** antes da chamada: `scratchpad/report-pais-original.json` (cabeçalho e as duas listas; não é o relatório byte a byte).
- **Chamada:** `update-rule`, key = a chave acima, `branchID` = LOCAL003, `changeDescription` = "Acrescenta coluna Name (Nome) à grade de País (DataTableEditorReport), ChangeRequest PXC-6, branch LOCAL003", `updates` com 15 `{}` e a entrada nova na posição 15 em cada lista.
- **Erro exato:** `Error updating rule: 500 Internal Server Error: "... pyExecutionError Rule update failed Update record failed: .Name is Unexposed Property Unexposed properties cannot be selected for classes mapped to external tables Release on commit locks for "20261116T170822.380 GMT" is not empty. ..."`
- **Leitura depois (`get-rule` e `list-rules` branch-only):** o relatório continua com a mesma chave `#20261116T164546.029 GMT`, em `Core_Branch_LOCAL003` 01-01-01. **Nenhuma nova versão.** O update falhou, então o conteúdo não mudou (checksum não relido: a visão resumida não o retorna).
- **O que o erro indica (leitura, não confirmado):** `.Name` é **propriedade não exposta** (sem coluna na tabela `pr_brc_core_data_pais_98393`). Pega não deixa selecionar propriedade não exposta em classe mapeada para tabela. Isso bate com a hipótese de que a UI, ao criar `Teste`, expôs a coluna na tabela, e MCP não expõe. **Não verificado:** se é a causa, e se `Name` pode ser exposta por outro caminho. A mensagem também cita "Release on commit locks ... is not empty", que não foi investigado.
- **Não repetido** (sem retry). Nenhuma outra escrita. **Não há relato de base:** nenhum ruleset base foi tocado (o erro não cita base).

## Receita principal: create-case + perform-action (VERIFICADA, 2026-11-16)

- **Status:** **verificada** com o caso `PEGA-AUTHORING PXDO-2` (Cidade). Confirmada pelo relato do operador (grade com coluna Name, abas e views no UX e no Records Manager, sem passo manual). mantenedor confirmou esta receita como principal e **tudo dentro da branch**.
- **Passos:**
  1. Preferência de branch da Core ligada em LOCAL003 (lida antes).
  2. `create-case` com `caseTypeID` = `Pega-Authoring-DataObject`, sem `content` (cria `PEGA-AUTHORING PXDO-2`, estágio Authoring, passo `Collect Rule Defaults`).
  3. `perform-action` em `ASSIGN-WORKLIST PEGA-AUTHORING PXDO-2!PZCOLLECTRULEDEFAULTS` com `actionID` = `pzCollectRuleDefaults` e o content: `{"pyCandidateObject": {"pyLabel": "Cidade", "pyDescription": "Cidade pertence a Estado. Nome único dentro do Estado."}}` e `pageInstructions` = APPEND em `pyCandidateObject.pyCandidateFields` com `pyLabel` "Name", `pyDataType` "Text", `pyDescription` "Nome da cidade", `pyIsPrimaryField` true.
- **Resultado:** síncrono. Caso em `Resolved-Completed` em ~8 s. Todas as regras criadas em `Core_Branch_LOCAL003` 01-01-01 (lista na seção "Cidade pelo agente interno" abaixo).
- **Conferência de tela (relato do operador, com prints):** grade de Records de Cidade com coluna Name; UX com "Cidade List", Details, Create e Edit; Records Manager com a aba Cidade (com Name), sem passo manual.
- **Limites verificados:** (a) o `Name` entrou na grade **nesta** receita, mas o mesmo campo por `update-rule` no País falhou ("Unexposed Property"). (b) Pela leitura, o pyDataType é texto livre no schema; os valores aceitos não estão no schema (não verificado). (c) Referência a outro data object: ver abaixo.
- **Alternativa histórica:** o híbrido (MCP `create-rule` de classe e propriedades + adoção e Configure source na UI), usado no País e no Estado. Fica como registro histórico da rodada.

## Cidade pelo agente interno (perform-action no PXDO-2, relato de leitura, 2026-11-16)

- **Pré:** preferência da Core lida antes: `pyBranch` = LOCAL003, `pyBranchDevToggle` = true.
- **Chamada:** `perform-action` em `ASSIGN-WORKLIST PEGA-AUTHORING PXDO-2!PZCOLLECTRULEDEFAULTS`, `pzCollectRuleDefaults`, com `pyCandidateObject` (Cidade) e `Name` (texto, primário). Uma vez, sem retry. Resposta: `action performed`, "Thank you! The next step in this case has been routed appropriately." Duração: ~8 s.
- **Síncrono:** o caso chegou ao fim dentro da mesma chamada. `pzCollectRuleDefaults` concluiu em 17:15:24, `pzCreateRuleAIAssistant` (`Utility2`, "Create Data Object") rodou de 17:15:24 a 17:15:32. Estado final: `pyStatusWork` = **Resolved-Completed**, estágio `Complete`. Não houve estado intermediário a esperar.
- **Regras criadas (todas em `Core_Branch_LOCAL003` 01-01-01, lidas por `list-rules`):**
  - Classe `BRC-Core-Data-Cidade` (`RULE-OBJ-CLASS BRC-CORE-DATA-CIDADE`), `pyInheritsFrom` = BRC-Core-Data. História `History-BRC-Core-Data-Cidade`.
  - Propriedade `Name` (`RULE-OBJ-PROPERTY BRC-CORE-DATA-CIDADE NAME #20261116T171530.091 GMT`), `Pega-Fields-Scalar-Text`, `pyIsPrimaryField` = true, `pyMaxLength` 256.
  - Data pages `D_Cidade` e `D_CidadeList`. Class metadata `BRC-Core-Data-Cidade`. Data object `Cidade` (`RULE-DATAOBJECT CIDADE #20261116T171525.282 GMT`).
  - Relatório da grade `DataTableEditorReport` de Cidade (`#20261116T171526.655 GMT`).
  - Views: `CidadePage` (`BRC-Core-UIPages`), `pyEdit`, `Cidade` (lista, `BRC-Core-UIPages`), `pyPrimaryFields`, `pyDataPreview`, `pyDetails`.
  - Insight `Cidade` (`Rule-UI-Insight`, `a3b11da9-bd63-460b-819c-f7f888ba7ced`).
- **Name na grade de Cidade: aparece.** `pyListFields` tem `.Name` ("Name") como 15º campo; `pyUIFields` tem `.Name` (visível, `pyHide` false). **Diferente de País** (onde o `update-rule` com `.Name` falhou por "Unexposed Property"). A diferença não foi explicada; pode estar na forma como o pipeline cria o relatório.
- **Tabela física:** `DATA-ADMIN-DB-TABLE BRC-CORE-DATA-CIDADE` existe: `pr_brc_core_data_cidade_22251`, banco `CustomerData`, `Core_Branch_LOCAL003`. **Colunas não verificadas** (a regra não as lista).
- **Localization:** nenhuma instância nova (a mais recente continua `#20261116T165252.256`).
- **Não verificado:** coluna `Name` na tabela; se o pipeline criou a tabela ou só a regra; regras em base (leitura não exaustiva).
- **Limpeza pela UI (se for o caso):** o caso `PXDO-2` (resolvido) e todas as regras de Cidade listadas acima, em `Core_Branch_LOCAL003`, incluindo a tabela `pr_brc_core_data_cidade_22251`, se a pessoa decidir apagar.

## Exclusão com filhos

- Não existe validação nativa na ação Delete nem no save plan (`dbDelete`, `simplepatch`, `simplesave`).
- O ponto de extensão documentado é uma opção **Activity como primeira opção do save plan** da data page gravável, com When `pyIsDelete`, antes do `dbDelete`. Assim o Delete da **tela** também passa pela verificação. É uma **exceção justificada** à regra "declarativo primeiro". A prova é o teste manual de excluir pela tela do Data Designer.

## Armadilhas

- **Verifique sempre onde a regra foi gravada:** *Records > Branches > <branch>* deve listar o que o agente criou. Mas a presença da branch nessa lista **não prova** que ela está selecionada: a prova é o cabeçalho `<APP> [Branch: <ID>]` (KI-029, reincidência de 2026-11-15).
- **Não use o Autopilot (sample data)** nem o modo Build do agente interno da Pega no meio do fluxo: escrevem fora do plano e do ChangeRequest. Registros de exemplo são dados, não regras, e não vão com a branch.
- **A chave não muda** depois que a tabela é provisionada ou que há registros: decida o modelo de chave **antes** do Configure source.
- **Conflito entre fontes** (skill de runtime x agente interno x documentação): resolva lendo as regras reais da aplicação (`get-rule`) e a documentação oficial; cite a evidência. A skill `methodology-case-data-modeling` fala em "criar data objects não é suportado": refere-se ao registro, e não à criação da classe por regra.
- **Artefatos do Spec Kit não levam host, URL, clientId nem usuário** (`pega-speckit-flow`).

## Documentação oficial consultada

- Adicionar tipo de dados existente (assistente do Data Designer), Pega Docs (versão antiga da ajuda; o fluxo é o mesmo).
- Fóruns da Pega: o assistente grava a classe em *Cases & data* da aplicação e cria uma instância de Rule-DataObject; `pyGUID` é a chave padrão quando "Automatically generate a unique ID" está ligado.

## Referência Cidade -> Estado: o que a leitura mostrou (2026-11-16, não executado)

Detalhes e fontes em `mcp-limitations.md`, seção "Referência Cidade -> Estado". Resumo para decidir o caminho:

- **Como o agente interno cria referência:** o pipeline do Blueprint cria a propriedade de referência (`pyDataType` = `reference`) só quando o alvo está no **mesmo build** (`pySelected`, mapa de GUID). Fora do build, não cria. Por isso a referência de Cidade para Estado, com Estado já existente, não sai da receita principal sem reconstruir a Cidade.
- **Por quê:** o passo `Clean` é o caminho silencioso: sem alvo no build, a propriedade simplesmente não aparece, sem erro.
- **Propriedade de referência (Page):** `pyPropertyMode` = `Page` (ou `PageList`), `pyPageClass` = classe do alvo, `pyType` = `Pega-Fields-Complex-Page` (ou `-List`), `pyDataObject` = data page do alvo. Não verificado se `create-rule` aceita esses atributos.
- **Escalar de referência:** é String com `pxAliasFor` = `.<DataObjetoRef>.<Propriedade>`. Não serve para o registro único de Cidade para Estado se o alvo for um Page.
- **Exposição da coluna:** o que faltou ver é a regra que expõe a propriedade (ou o relatório). Os `Name` lidos não têm atributo de coluna preenchido. **Teste não aparece pelo MCP**, então não dá para comparar com a UI.

**Caminho recomendado até haver leitura completa:** referência pela UI (`+ Add Field` com tipo de referência, como no playbook, "Campo Teste pela UI"). O MCP só entra depois que a propriedade criada pela UI for lida com `get-rule` full e comparada com a proposta de `create-rule`.

**Não concluído:** payload exato de `create-rule`; `pyDataObject` de Estado; caminho de referência em relatório; se a view aceita o campo. Ver lista completa em `mcp-limitations.md`.

## Itens abertos herdados da rodada de 13/11

Lista de pendências da análise de lacunas (2026-11-16). Cada item diz o que está verificado e o que não está. Detalhes e fontes em `mcp-authoring-limits.md` (seção de 2026-11-13).

- **Decisão A: chave `pyGUID` na adoção de Estado.** *Verificado:* Estado e Cidade usam `pyGUID` como chave (`pyKeyDefList` = ID → `pyGUID`, `pyAutogeneratedKey` = true). Decisão do usuário (2026-11-13), registrada. País mantém `Name`, por ter sido definido antes da adoção.
- **Divergência em Estado: `pyListDataPageInfo` sem `pyPageName` e bindings de texto ausentes.** *Aberto.* *Verificado:* ausência na leitura de 2026-11-13. *Não verificado:* se a ausência continua hoje (não relido nesta rodada). Não corrigido.
- **Valor gravado da referência (`pzInsKey`, T018).** *Não verificado.* Falta um registro de Estado com País preenchido. O MCP não cria registro de dados.
- **Contagem da unicidade incluindo o próprio registro.** *Não verificado.* Risco de a Declare Expression contar o próprio registro na atualização. Verificar no piloto de Estado.
- **Data pages com parâmetro: sintaxe em Declare Expression.** *Não verificado.* *Verificado:* a data page de Cidade (`D_Cidade`) tem parâmetro `pyGUID` (`pyAltKeyStorageField` = `pyGUID`). A sintaxe `D_X[param: ...]` em Declare Expression não foi lida.
- **Referência de Cidade para Estado (nome a confirmar).** *Não verificado.* *Verificado:* a Cidade gerada pela receita (2026-11-16) não tem propriedade de referência; tem `Name` e a chave `pyGUID`.
- **Limpeza de registros e regras de teste.**
  - *Verificado (2026-11-16):* `BRC-Core-Data-Teste` e `Teste2` não aparecem no índice; `PaisRef` também não aparece. A propriedade `Pais` de Estado (branch LOCAL001) não aparece mais no índice.
  - *Não verificado:* registro do Autopilot ("United States") e registros de teste (não há leitura de dados nesta rodada).
  - Remoção de regra só pela UI, com aprovação. O agente não tem ferramenta de exclusão.

## Referência e grade de Records

Registro de conhecimento que não pode se perder. Verificado = lido por `get-rule` ou visto em relato identificado. Não verificado = sem evidência registrada.

- **(a) A grade de Records não mostra colunas de referência.**
  - **Verificado (leitura de regra):** `DataTableEditorReport` de Estado, criada antes da propriedade `Pais` existir, sem `Pais` em `pyListFields` nem em `pyUIFields` (`mcp-limitations.md`, seção 18). Essa leitura foi feita em 2026-11-15, não em 2026-11-13.
  - **Verificado (relato da pessoa):** a referência `Pais` foi criada pela tela, no mesmo dia (`status.md` da rodada de 13/11, seção "Leitura após o campo Data Reference `Pais` em Estado"). A criação não foi lida pelo agente como evento.
  - **Não verificado:** o relatório de Estado depois da referência. Não há releitura de `pyListFields` e `pyUIFields` com `Pais` presente.
  - **Não verificado:** referência criada pelo agente (`create-rule`) e a grade. A tentativa de 2026-11-13 (`PaisRef`, cópia embutida) não tem releitura da grade registrada.
- **(b) Escalar criado pela UI entra na grade; `Name` criada por MCP não entra.**
  - **Verificado:** `Teste` (escalar, criado pela UI) aparece em `pyListFields` (15 campos) e em `pyUIFields` visível do relatório de País (`mcp-limitations.md`, seção 18, linha ~935).
  - **Verificado:** `update-rule` do relatório de País com `.Name` falhou com `.Name is Unexposed Property` ("Unexposed properties cannot be selected for classes mapped to external tables"). O relatório ficou sem `.Name` (`mcp-limitations.md`, seção 18, linha ~947).
  - **Verificado:** a receita principal incluiu `Name` na grade da Cidade (`pyListFields` e `pyUIFields` com `.Name`, visível).
- **(c) `update-rule` do relatório: reler sempre.** **Não verificado** que haja caso de "updated successfully" sem gravação. O que está verificado é o erro acima. Regra de prudência: depois de qualquer `update-rule` de relatório, reler a regra (`get-rule` full) e conferir `pyListFields` e `pyUIFields`.
- **(d) Formulário com referência.** **Não verificado pelo agente.** Relato do mantenedor, sem registro de leitura: o formulário (Edit e Add Record) mostra a referência como combobox e lista os registros do pai quando a lista do pai tem `Name`. A origem exata do relato não está registrada.
- **(e) Hipótese, não verificada:** a grade de Records mostra só propriedades escalares. A referência teria de ser incluída na grade por outro mecanismo, ou não entra. Confirmar na documentação oficial (backlog do ROADMAP).

## Cidade → Estado: estado verificado (2026-11-16)

- **Propriedade `Estado` em Cidade: criada e lida** (`RULE-OBJ-PROPERTY BRC-CORE-DATA-CIDADE ESTADO #20261116T205510.211 GMT`, `Core_Branch_LOCAL004` 01-01-01). Mesmos atributos de referência da propriedade País de Estado; `pzEntryCode` `S*NBRC-Core-Data-Estado`.
- **Views de Cidade com o campo Estado (combobox, fonte `D_EstadoList`, valor `.Estado.pyGUID`, exibe `.Estado.Name`):** `pyPrimaryFields` e `pyEdit`, gravadas e relidas. Camadas (`pxViewMetadata`, `pxContextMetadata`, `pxDependencies`) acompanharam o conteúdo sem segunda atualização.
- **Formulário e persistência de Cidade → Estado: NÃO testados.** Não há relato do mantenedor sobre isso. O único teste de formulário e persistência relatado é o de Estado → País.

## Região e Município (2026-11-16, branch LOCAL004 reutilizada, CR PXC-7)

- **Decisão do mantenedor:** reutilizar `LOCAL004` (CR `PEGAACCEL PXC-7`); classes sem acento e rótulos com acento; referência criada pelo agente, com views.
- **Região:** receita principal (`PEGA-AUTHORING PXDO-6`) com rótulo "Regiao" (para a classe sem acento). Classe `BRC-Core-Data-Regiao`, chave `pyGUID`, data pages `D_Regiao` e `D_RegiaoList`, relatório, Name e views automáticas gerados em `Core_Branch_LOCAL004` 01-01-01.
  - **Rótulo da classe ajustado:** `update-rule` em `pyLabel` = "Região". Releitura `get-rule` full: "Região" (verificado).
  - **Não ajustado:** o `Rule-DataObject` "Regiao" (`RULE-DATAOBJECT REGIAO`), `D_RegiaoList` ("List Regiao"), as views de lista e página ("Regiao", "RegiaoPage"), o Insight e a aba do Records Manager. `update-rule` recusa `Rule-DataObject` (tipo não suportado). **Não verificado** se o rótulo do data object aparece como "Regiao" na UI.
- **Município:** receita principal (`PEGA-AUTHORING PXDO-7`) com rótulo "Municipio". Classe `BRC-Core-Data-Municipio`. `pyLabel` da classe ajustado para "Município" (resposta do `update-rule` confirmada; releitura full **não feita**). Mesmas ressalvas de rótulo de Região.
- **Referência Município → Região:** propriedade `Regiao` (rótulo "Região"), criada por `create-rule` em `Core_Branch_LOCAL004` 01-01-01 (`RULE-OBJ-PROPERTY BRC-CORE-DATA-MUNICIPIO REGIAO #20261116T212126.489 GMT`). Releitura full: `pyPropertyMode` Page, `pyPageClass` BRC-Core-Data-Regiao, `pyDataObject` D_Regiao, AUTOMATIC, `pyIsReference` e `pyIsAssociation` true, `pyDOParamList` `pyGUID` = `.Regiao.pyGUID`, `pzEntryCode` `S*NBRC-Core-Data-Regiao`, mesmo `pyDefaultExpression` da modelo.
- **Views de Município:** `pyPrimaryFields` e `pyEdit` com o campo Região (combobox, `D_RegiaoList`, `.Regiao.pyGUID`, exibe `.Regiao.Name`). Gravadas e relidas em full; conteúdo e camadas conferem.
- **Não verificado:** formulário e persistência de Município → Região (não testados); Rule-Obj-Association para Município → Região (não criada; não verificado se necessária); grade de Records não mostra referência (ver seção "Referência e grade de Records").

## Experimento de rótulos com acento em Região (2026-11-16, LOCAL004, Core, uma atualização por regra)

Decisão do mantenedor: classe, data page e propriedade sem acento; rótulo com acento. Teste só em Região, com releitura `get-rule` full depois de cada `update-rule`. Resultado por tipo de regra:

| Item | Tipo | Resultado | Fonte |
|---|---|---|---|
| View de lista REGIAO | Rule-UI-View | Aceito, gravado, releitura: `pyLabel` = "Região List". Segunda atualização em `pxViewMetadata` (título "@L Região List") aceita e relida. | `RULE-UI-VIEW BRC-CORE-UIPAGES REGIAO #20261116T212005.053 GMT` |
| `pyJsonConfig` da view de lista | camada da view | Não atualizado: continua "@L Regiao List". | mesma regra, releitura |
| D_Regiao | Rule-Declare-Pages | Aceito, gravado, releitura: `pyLabel` = "Região". `pySaveOptionClassLabel` continua "Regiao". | `RULE-DECLARE-PAGES D_REGIAO #20261116T212004.002 GMT` |
| D_RegiaoList | Rule-Declare-Pages | Aceito (com aviso pré-existente: `pyPassCurrentParamPageForActivity` não encontrado em `/pyDataSourceList/0`), gravado, releitura: `pyLabel` = "List Região". `pyModalTitle` do datasource continua "List Regiao". | `RULE-DECLARE-PAGES D_REGIAOLIST #20261116T212004.298 GMT` |
| Rótulo da classe | Rule-Obj-Class | Aceito e relido em Região: "Região". | `RULE-OBJ-CLASS BRC-CORE-DATA-REGIAO` |
| Rule-DataObject REGIAO | Rule-DataObject | **Impossível por MCP.** `update-rule` recusa o tipo. | Erro: "rule type 'RULE-DATAOBJECT' is not supported by update-rule" |
| Insight 2AB9190F-8179-4DC5-9377-AB5E6DE15B2E | RULE-UI-INSIGHT | **Impossível por MCP.** `update-rule` recusa o tipo; a lista de tipos suportados não tem Insight. Experimento interrompido aqui, por instrução de parar no erro. | Erro: "rule type 'RULE-UI-INSIGHT' is not supported by update-rule" |
| Página de UI REGIAOPAGE | Rule-UI-View | **Não testado** (o experimento parou no erro do Insight). | — |
| Flow action Create | Rule-Obj-FlowAction | **Não testado** (o experimento parou no erro do Insight). | — |
| Aba do Records Manager (landing) | — | Não aplicável: não há aba de Região no landing. | — |

**Consequência para o procedimento:** os rótulos das data pages, da classe e da view de lista podem ser ajustados por `update-rule`. Os rótulos do Rule-DataObject e do Insight não podem (pelo MCP), e os das camadas `pyJsonConfig` e `pySaveOptionClassLabel` não foram atualizados. Página de UI e flow action continuam por verificar.

**Não verificado:** se "Regiao" aparece na tela (Data Designer, grade, Insight) depois dos ajustes acima. Não há captura de tela nem relato do mantenedor sobre isso.

## Aba de Região e de Município no Records Manager (leitura e tentativa, 2026-11-16, LOCAL004, Core)

**Onde fica o rótulo da aba.** A landing `RULE-UI-VIEW-LANDINGPAGE BRC-CORE-UIPAGES RECORDMANAGER #20261116T200611.728 GMT` (Core_Branch_LOCAL004 01-01-01) tem o `pyContent` "Tabs" com um item por data object. Cada item tem `pyLabel` (o rótulo da aba) e `pyRuleName` (a view da aba). O rótulo também aparece em `pxViewMetadata` como `inheritedProps` `label` = "@L <rótulo>".

**Estado lido hoje (verificado):**

| Aba | `pyLabel` no `pyContent` | `inheritedProps` label | View da aba | Rótulo da classe (`RULE-OBJ-CLASS`) |
|---|---|---|---|---|
| País | País | @L País | PaísPage | País (com acento) |
| Estado | Estado | @L Estado | EstadoPage | Estado |
| Cidade | Cidade | @L Cidade | CidadePage | Cidade |
| Região | **Regiao** (sem acento) | @L Regiao | RegiaoPage (pyLabel "Regiao") | **Região** (com acento) |
| Município | **Municipio** (sem acento) | @L Municipio | MunicipioPage | **Município** (com acento) |

**Datas (verificado pelo que a leitura permite):**
- Landing: insKey de 2026-11-16 20:06:11 GMT. Esse é o instante de criação da regra, não de cada aba. O conteúdo das abas de Região e Município não tem data própria. As views de página das duas são de 21:20 (RegiaoPage 21:20:05; MunicipioPage 21:20:49 GMT).
- Classe de Região: criada 21:20:02 GMT (`pxCreateDateTime` do ID). A data da atualização do rótulo para "Região" não aparece na leitura da regra.
- Classe de Município: criada 21:20:46 GMT. A atualização do rótulo ("Município") não tem data na leitura; a resposta do `update-rule` confirmou, mas sem releitura full registrada antes desta.

**Diferença observada pelo mantenedor (Records Manager):** a aba de Município aparece com acento, a de Região sem acento. A leitura da landing mostra as duas abas gravadas sem acento. Então o que aparece na tela para Município não vem do `pyLabel` gravado na landing.

**O que pode explicar (hipótese, não verificada):** o Records Manager pode montar o rótulo da aba a partir de outra fonte em tempo de execução (por exemplo, o rótulo da classe ou do data object, ou a localização `@LR`). Só a Região tem rótulo de classe com acento gravado e aba sem acento, o que não confirma nem descarta essa hipótese.

**O que não dá para concluir:** a causa da diferença; se o Município aparece com acento por cache, pela localização ou por outra regra; quando cada aba foi gerada (a leitura não traz data por aba); se o agente pode ajustar a aba (ver a tentativa abaixo).

**Tentativa de correção da aba de Região (2026-11-16, uma tentativa):** `update-rule` na landing, trocando `pyLabel` "Regiao" por "Região" no `pyContent` (com `listUpdateMode` replace). Resultado: recusado pelo tipo, com o texto exato: "rule type 'RULE-UI-VIEW-LANDINGPAGE' is not supported by update-rule". O tipo `Rule-UI-View-LandingPage` não está na lista de tipos suportados. Não houve escrita. A aba de Região continua "Regiao", e a correção precisa ser feita pela UI do Records Manager (ou por outro caminho ainda não verificado).

**Ordem das operações verificada até aqui (LOCAL004):**
1. Criar o data object pela receita principal com rótulo **sem acento** (ex.: "Regiao"). O nome da classe sai sem acento: `BRC-Core-Data-Regiao`.
2. Ajustar o rótulo da classe por `update-rule` (`Rule-Obj-Class`, `pyLabel` = "Região"). Região: releitura full feita, rótulo "Região" confirmado.
3. Ajustar os rótulos das data pages e da view de lista por `update-rule` (ver a seção "Experimento de rótulos com acento em Região", acima).
4. A aba do Records Manager aparece na landing com o rótulo que existia na criação. Não há passo do agente que a regenere com o rótulo novo: a tentativa acima foi recusada. **Não verificado:** se a receita ou o pipeline gera a aba, e quando (a leitura não mostra o momento).
5. Rótulos que o MCP não altera: Rule-DataObject, Insight, landing RecordManager (tipo recusado), `pyJsonConfig` da view de lista, `pySaveOptionClassLabel`, `pyModalTitle`. Pela UI, ou não verificado.

**Não verificado:** página de UI REGIAOPAGE e flow action Create não foram tocadas. Como a aba de Região ficou sem acento, a aparência final na tela é "Regiao" até que a UI seja ajustada.

## Localização (@L) e o rótulo da aba de Município (leitura, 2026-11-16, Core, sem escrita)

Pista do mantenedor: o rótulo da aba pode ser uma chave de localização. Resultado da leitura:

- **Forma do rótulo da aba na landing (verificado):** o `pyLabel` do `pyContent` é texto puro: "Regiao" e "Municipio", sem `@L`. O prefixo `@L` aparece só em `pxViewMetadata`, como `inheritedProps` `label`: "@L Regiao" e "@L Municipio". A chave é o texto depois de "@L ": `Regiao` e `Municipio` (exato, sem acento).
- **Views das abas (verificado):** `RegiaoPage` (pyLabel "Regiao", `@LR BRC-CORE-UIPAGES!VIEW!REGIAOPAGE`) e `MunicipioPage` (pyLabel "Municipio", `@LR BRC-CORE-UIPAGES!VIEW!MUNICIPIOPAGE`). A landing usa `@LR BRC-CORE-UIPAGES!PAGE!RECORDMANAGER`.
- **Regra de localização encontrada:** `RULE-UI-LOCALIZATION @BASECLASS LABEL!PYFIELDLABELS #20261116T200613.061 GMT`, `pyRuleSet` `Core_Branch_LOCAL004` 01-01-01, `pyLocaleName` "pyFieldLabels". Foi copiada de outra aplicação (`pyPreviousApplicationName` TravelNow; `pxMoveOriginalRuleSet` Enrollment_Branch_adminStudioConst). Sincronizada em 2026-11-13 20:17:21 GMT (`pxMergeSynchronized`). Conteúdo (`pxLocaleJson`), entradas relevantes:
  - `BRC-Core-Data-Municipio` → `Regiao` → `"Região": "Região"` (rótulo da propriedade Região no formulário de Município) e `Name`.
  - `BRC-Core-Data-Regiao` → só `Name`.
  - `BRC-Core-Data-Estado` → `País` → `"País"`; `BRC-Core-Data-Cidade` → `Estado` → `"Estado"`.
  - Não há entrada com `Municipio`, `Município`, `Regiao` ou `Região` como rótulo de aba ou de classe.
- **Busca no índice (verificado):** `Municipio`, `Município`, `Regiao` e `Região` (com `fullText`) retornam regras de data object, classe, propriedade, views e a landing. Nenhuma regra de localização com a chave de aba (`MUNICIPIOPAGE`, `REGIAOPAGE`, `RECORDMANAGER` como chave de localização) foi encontrada no índice.
- **Tipo de localização no update-rule (verificado pela lista de tipos suportados, sem executar):** `Rule-UI-Localization` não está na lista de tipos aceitos por `update-rule`. Não é possível alterar essa regra pelo MCP.

**Explica a diferença (Município com acento, Região sem)?** Não, pelo que foi lido. A regra de localização só tem o rótulo com acento da propriedade Região dentro do Município, não o rótulo da aba. As abas estão em texto puro na landing, e as chaves `Municipio` e `Regiao` não têm entrada de localização na regra lida.

**Não verificado:**
- Como o Records Manager resolve `@L <texto>` no runtime, e se procura a chave na regra de localização, em outra regra ou no catálogo da plataforma. Não há regra com a chave `Municipio` encontrada pelo MCP.
- Se o rótulo que a tela mostra para Município vem de outra fonte (cache de sessão, localização do navegador ou regra da plataforma).
- Quando cada entrada de localização de Região e Município foi gravada: a regra não traz data por entrada (só a data da regra, 20:06:13 GMT).

## Seção (spec 002, branch LOCAL005, CR PEGAACCEL PXC-8, 2026-11-16)

Execução com o "sim" do mantenedor. Ordem real, com o que foi lido:

1. `create-case` `Pega-Authoring-DataObject` (sem content): caso `PEGA-AUTHORING PXDO-8`.
2. Preferência lida antes do `perform-action`: `pyBranch` = LOCAL005, `pyBranchDevToggle` = true (a pessoa ligou na UI).
3. `perform-action` `pzCollectRuleDefaults` com label "Secao" (sem acento) e campo `Name` (APPEND em `pyCandidateFields`). Sucesso.
4. Regras criadas, todas com `pyRuleSet` = `Core_Branch_LOCAL005` e versão 01-01-01, verificadas por `get-rule` full: classe `BRC-Core-Data-Secao` (chave `pyGUID`, `pyAutogeneratedKey` true, `pyCreateDedicatedTable` true), `D_Secao` (savable, parâmetro `pyGUID`, `ObjOpen`), `D_SecaoList` (ReportDefinition), `Name` (String, Text, máximo 256, `pzEntryCode` sTN256), relatório `DataTableEditorReport`, `Rule-DataObject` `SECAO`.
5. Rótulos ajustados por `update-rule` (uma regra por vez, releitura full de cada uma):
   - classe: "Secao" para "Seção" (confirmado);
   - `D_Secao`: "Secao" para "Seção" (confirmado);
   - `D_SecaoList`: "List Secao" para "List Seção" (confirmado, com o aviso pré-existente `pyPassCurrentParamPageForActivity`, não bloqueante).
6. **Efeito colateral observado:** o `update-rule` de `D_Secao` e de `D_SecaoList` devolveu `autoFilled` com `pyPostActivityParams` = um item com `pyName` vazio. Na releitura, `D_SecaoList` ficou com `pyPostActivityParams` = `[{pyName: ""}]`. Não foi corrigido. Registrado como observação, não como erro de gravação.
7. **Landing (RecordManager):** a versão em `Core_Branch_LOCAL005` tem seis abas (País, Estado, Cidade, Regiao, Municipio, Secao). A aba de Seção está com `pyLabel` "Secao" e `@L Secao` em `pxViewMetadata`, sem acento, igual a Região: o rótulo herdado é o da criação. A landing ganhou nova versão no `insKey` (21:50:09 GMT), o que é a primeira observação de que o `insKey` muda quando uma aba é adicionada.

**Não feito nesta etapa:** rótulos "Secao" em `pySaveOptionClassLabel` de `D_Secao` e `pyModalTitle` de `D_SecaoList` (camadas, não atualizadas, como em Região); rótulo da view de lista `Secao` (ainda não ajustado, fora do passo aprovado); `Rule-DataObject` `SECAO` (tipo não suportado por `update-rule`); Insight (tipo não suportado); flow action `Create` (não ajustado); aba da landing (tipo não suportado por `update-rule`).

**Próximo passo:** Produto (novo "sim"). Depois, a referência Produto → Seção pela UI, com a leitura da regra gerada.

## Produto (spec 002, branch LOCAL005, CR PEGAACCEL PXC-8, 2026-11-16)

- Preferência lida antes do `perform-action` (LOCAL005, toggle ligada). Caso `PEGA-AUTHORING PXDO-9`, label "Produto" (sem acento, sem necessidade de ajuste de rótulo), campo `Name`.
- Regras lidas por `get-rule` full, todas em `Core_Branch_LOCAL005` 01-01-01: classe `BRC-Core-Data-Produto` (chave `pyGUID`), `D_Produto` (savable, parâmetro `pyGUID`), `D_ProdutoList` (ReportDefinition, rótulo "List Produto"), `Name` (String, Text, máximo 256, `pzEntryCode` sTN256) e `Rule-DataObject` PRODUTO.
- Nenhum `update-rule` foi necessário: o nome não tem acento, então os rótulos gerados já estão corretos. O efeito colateral de `pyPostActivityParams` (visto na Seção) não apareceu, porque não houve update nessas regras.
- Pendente: referência Produto → Seção (pela UI, sem Required), depois leitura da regra gerada.

## Referência Produto → Seção pelo agente (spec 002, LOCAL005, 2026-11-16)

Decisão do mantenedor: referências pelo agente (`pega-data-reference`, alternativa B), sempre. Ordem real:

1. Leitura do modelo: `RULE-OBJ-PROPERTY BRC-CORE-DATA-ESTADO PAÍS #20261116T202333.557 GMT` (full), com `pzEntryCode` `S*NBRC-Core-Data-País`, `pyPropertyMode` Page, `pyDataObject` `D_País`, `pyDOParamList` `pyGUID` = `.País.pyGUID`, `pyDefaultExpression` e `pyWillChange`.
2. Alvo pronto: `D_SecaoList` e a propriedade `Name` de Seção lidas por `get-rule` full (já feito no passo de Seção).
3. `create-rule` `Rule-Obj-Property` na LOCAL005: `pyPropertyName` = `Secao` (sem acento), `pyLabel` = "Seção", `pyClassName` = `BRC-Core-Data-Produto`, `pyPageClass` = `BRC-Core-Data-Secao`, `pyDataObject` = `D_Secao`, `pyIsReference` e `pyIsAssociation` true, `pyDOParamList` = `.Secao.pyGUID`, `pyDefaultExpression` e `pyWillChange` no formato do modelo. Sucesso.
4. Releitura full de `RULE-OBJ-PROPERTY BRC-CORE-DATA-PRODUTO SECAO #20261116T215526.732 GMT`: `pzEntryCode` `S*NBRC-Core-Data-Secao`, todos os atributos do modelo iguais (com a classe de Produto/Seção no lugar de Estado/País). Diferença: nenhuma. Não há `Rule-Obj-Association` (igual a Cidade → Estado, não verificado se é necessária).
5. Views: `pyEdit` e `pyPrimaryFields` de Produto, `update-rule` com `listUpdateMode` replace, um por view. Em `pyEdit`, o campo novo ficou com `pxObjClass` `Pega-UI-Content-Field-Data-Reference` (combobox, `D_SecaoList`, `.Secao.Name`, `.Secao.pyGUID`), e a camada `pxViewMetadata` foi atualizada sem segunda atualização. `pyPrimaryFields` com a mesma estrutura. Releituras full das duas: conteúdo e camadas conferem.
6. Erro de payload na primeira tentativa de `pyEdit`: a estrutura estava com um nível de `pyContent` a mais. Validação recusou antes de gravar. Corrigida e gravada na segunda tentativa.

**Verificado pelo mantenedor (2026-11-16, LOCAL005):** formulário e persistência de Produto → Seção. É relato do mantenedor; o agente não executou o teste de tela.

**Não verificado:** `Rule-Obj-Association` para Produto → Seção; obrigatoriedade (`Required`) da referência; a grade não mostra a referência (limitação conhecida, ver seção "Referência e grade de Records")

## Conjunto nativo de regras por data object (verificado na Core, 2026-11-16)

**Rótulo: checklist de leitura pós-receita.** Não é receita de criação. Use depois do `pzCollectRuleDefaults` e da receita principal para conferir se o conjunto ficou completo. Os nomes são do data object País (`<X>` = nome sem acento, ex.: `País`).

**Fonte:** `specs/001-paises-estados-cidades/status.md`, seção "Correção da lista do País" (2026-11-16). Regras do País na branch `Core_Branch_LOCAL004` 01-01-01. A lista nativa de 23 regras é a referência.

**Lacuna de leitura observada:** `list-rules` por classe (`className`) não traz Portal, Routing nem Flow Action, porque essas regras não têm essa classe. Para encontrá-las, usar `list-rules` por tipo e por nome (`ruleType` + `ruleName`).

**Regras identificadas (21):**

1. Classe (`RULE-OBJ-CLASS`).
2. Histórico.
3. Rule-DataObject.
4. Class metadata.
5. Data page `D_<X>` (savable).
6. Data page `D_<X>List` (lista).
7. Relatório `DataTableEditorReport`.
8. Propriedade `Name` (em `pyListFields` e em `pyUIFields`, visível).
9. View automática `pyPrimaryFields`.
10. View automática `pyEdit`.
11. View automática `pyDataPreview`.
12. View automática `pyDetails`.
13. Flow action `Create`.
14. View `<X>` (ListView).
15. View `<X>Page` (OneColumnPage).
16. Insight.
17. Landing `RecordManager` (com a aba do data object).
18. Portal `WebPortal` (cópia na branch de portais base).
19. Portal `DefaultMobile` (cópia na branch de portais base).
20. Portal `PegaEmailManager` (cópia na branch de portais base).
21. `pyRoutingTable` (cópia na branch: `RULE-UI-ROUTING PYROUTINGTABLE`, #20261116T200610.024).

**Não identificadas: 2 das 23 da lista nativa.** Sem a lista nativa não é possível dizer quais são. Pedido ao mantenedor, pendente. Até lá, o checklist vale para as 21 listadas, sem afirmar que é completo.

**Flow action Create:** verificada em País, Estado, Cidade e Seção (todas em ruleset de branch), 2026-11-16, por leitura de `ruleType` e `ruleName`; fonte: relatórios das specs 001 e 002, hoje só em backup local.
