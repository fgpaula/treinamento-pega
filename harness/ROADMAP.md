# Roadmap de construção

Estado em 2026-11-17. Cada linha cita o arquivo que comprova. **Feito**: existe e foi usado. **Parcial**: existe, mas falta parte da entrega. **Pendente**: não existe no repositório.

| Parte | Entrega | Estado | Evidência (arquivo) |
|---|---|---|---|
| 1 | Plano, curadoria e esqueleto do repositório | **feito** | `harness/CURATION.md`, `harness/ARCHITECTURE.md`, estrutura de `harness/` |
| 2 | Preflight, registro de integrações, geradores de MCP e agentes por ferramenta, `sync-harness.ps1` e integrações do Spec Kit para Claude Code e Codex | **parcial** | Preflight: `scripts/preflight-tools.sh` e `.ps1`, `scripts/preflight-network.sh` e `.ps1`. Gerador de MCP: `scripts/mcp-config.sh` (commit `2a7f974`). `scripts/sync-harness.ps1` existe. Spec Kit em copilot, claude e codex: saída do `preflight-tools.sh` no clone limpo de 2026-11-17 (relato de execução, não registrado em arquivo). Agentes por ferramenta: `harness/agents/` tem 9 papéis; a geração por ferramenta **não verificada** |
| 3 | Contexto Pega e Infinity 26 (convenções, glossário, ADRs, perfil da aplicação) | **parcial** | `harness/context/conventions.md` e `glossary.md` marcados "a preencher (Parte 3)" em `harness/context/README.md`. ADRs: `harness/context/adr/` (criados em 2026-11-17). Perfil: só `harness/apps/_template/profile.md`; **nenhum perfil de aplicação** |
| 4 | Skills e agentes: conteúdo real, migrando do `pega-sdd-toolkit` e adaptando do Wicked | **parcial** | 17 skills em `harness/skills/`, 12 com a marca "rascunho" (`grep` de `rascunho`). 9 agentes em `harness/agents/`. Migração do `pega-sdd-toolkit` **não verificada**: o nome aparece só neste arquivo |
| 5 | Estado por mudança e gates de fase em uso | **parcial** | Gates: `harness/gates/phase-gates.md`. Estado: `specs/<id>/status.md`, usado nas specs 001 e 002 (apagadas em 2026-11-17; backup em `~/backups/pega-harness/`). Skill `pega-status-update` existe |
| 6 | Revisor independente e requisitos de segurança | **parcial** | `harness/agents/pega-reviewer.md` e `pega-security.md`; skill `pega-security-requirements`. Uso em rodada real **não verificado** (nenhum artefato de revisão no repositório) |
| 7 | Enforcement: permissões do MCP, proteções de Git/CI e hooks nativos | **parcial** | `scripts/setup-readonly.sh` (hook pre-push). No clone limpo de 2026-11-17 o hook estava inativo (relato). Permissões do MCP e CI **não verificadas**. `.claude/settings.local.json` tem permissões locais, ignoradas pelo Git |
| 8 | Evals de regressão e telemetria; primeiro caso: dry-run com User Story real | **parcial** | `harness/evals/scenarios.yaml` com cenários e `harness/evals/README.md`. Execução nas três ferramentas **não verificada** (sem registro de execução). Telemetria e dry-run com User Story real **não verificados** |

## Decisões em aberto

- Licença e permissão para copiar conteúdo do Wicked para este repositório. Sem decisão registrada.
- Nome e distribuição final (marketplace privado, plugin Copilot). Sem decisão registrada.
- Quais ferramentas e superfícies o time usa de fato (VS Code, Copilot CLI, Claude Code, Codex). Sem decisão registrada.

## Decisão que deixou de valer: "primeira aplicação Pega alvo"

- **Antes:** a lista de decisões em aberto perguntava qual seria a primeira aplicação Pega alvo do harness.
- **Agora:** não há aplicação-alvo fixa. O `pega-preflight` (passo 4, 2026-11-17) pergunta à pessoa a aplicação do ambiente dela, e o contexto de authoring é a aplicação do autor e do ChangeRequest (`AGENTS.md`, "Contexto de authoring").
- **Fato, não decisão:** até 2026-11-17 todo o trabalho de authoring registrado foi feito na aplicação Core (ver `harness/context/data-object-playbook.md`).

## Alvo: paridade com o agente interno (decisão do mantenedor, 2026-11-15)

- **Alvo:** o harness deve atingir paridade com o que o agente interno da Pega entregou para `BRC-Core-Data-Cidade`: views automáticas (`pyPrimaryFields`, `pyEdit`, `pyDataPreview`, `pyDetails`, `Create`), lista (`Cidade`), página (`CidadePage`) com Insight, entrada no landing page `RecordManager` e a inclusão no `RecordManager` e nos portais.
- **Receita-alvo lida (fato):** `harness/context/internal-agent-data-object-recipe.md`.
- **Não é solução pronta:** a receita é um alvo de leitura. Gerar ou reproduzir qualquer item depende de experimento e de decisão do mantenedor (E8 e E7 em `ROADMAP`, e a investigação de fonte oficial).

## Receita principal de data object (validada em 2026-11-16, PXDO-2)

- **Status:** **validada.** `create-case` (`Pega-Authoring-DataObject`, **sem content**) + `perform-action` em `pzCollectRuleDefaults` criou, dentro da branch LOCAL003, a classe, as propriedades, as data pages, o class metadata, o data object, o relatório da grade, as views, o Insight e a aba do Records Manager. Caso: `PEGA-AUTHORING PXDO-2` (Cidade), resolvido em uma chamada, sem retry.
- **Fonte:** `harness/context/data-object-playbook.md`, seção "Receita principal: create-case + perform-action (VERIFICADA)". Não duplicar aqui.
- **Não coberto:** referência entre data objects (usar `+ Add Field` na UI); valores de `pyDataType` além de "Text"; limpeza de regras e casos (sem ferramenta).

## Alternativa histórica: receita híbrida (desenho 1, 2026-11-15)

> **Histórico (não é a referência atual).** Substituído pela receita principal acima, validada em 2026-11-16. Mantido como registro das decisões e dos experimentos.

- **Decisão (2026-11-15):** o harness gera pelo agente o que o MCP consegue criar, e a pessoa faz no Data Designer o que o MCP não cria. Esse é o desenho 1 da receita de paridade (`context/internal-agent-data-object-recipe.md`).
- **Motivo (fatos e relatos, cada um marcado):**
  - O MCP não cria `Rule-UI-Insight`: `create-rule` recusa com "rule type 'Rule-UI-Insight' is not supported by create-rule" (verificado nesta sessão).
  - O MCP não cria `Rule-UI-View-LandingPage` pelo fluxo de `create-rule` (relato do operador, registrado em `context/mcp-authoring-limits.md`).
  - `run-data-page`, `perform-action` e `trigger-optional-process` não executam activity: o schema aceita só data page, ação de assignment e processo opcional de um caso (verificado nesta sessão).
  - O diálogo "Data Types" e o "+" do Data Designer não oferecem lista nem aba para objeto existente (relato do operador; não verificado por mim).
  - O agente interno só cria objeto novo: `pzCreateDataObject` cria a classe, mas não altera objeto existente (leitura da activity; o `pzAddDataType` tem o ramo `EXISTING`, ver pendência i).
- **Consequência:** a camada de manutenção (Insight, página e aba do RecordManager) fica manual, com roteiro em `context/data-object-playbook.md`, seção "Camada de manutenção (passos manuais)". Os passos manuais ficam "aguardando relato do operador" até ele enviar a sequência de telas.
- **Não apaga nada:** a receita, o playbook e os experimentos continuam como estão. A decisão só acrescenta o desenho adotado.

### Pendências abertas (2026-11-15)

- **(i) `pzAddDataType`, ramo `EXISTING`:** o corpo de `pzAddDataType` foi lido (receita, seção "`pzAddDataType`"). Não verificado: onde o valor `EXISTING` é definido e o efeito do ramo. Chamadores: só a flow action `pzAddDataType` foi confirmada; os wrappers e os demais candidatos do `fullText` não foram lidos.
- **(ii) Renderização da view `Pais`: RESOLVIDA (2026-11-15, em tela).** A view de lista criada pelo MCP (`Rule-UI-View`, `casetypelist`, `Pais`) **não aparece** em UX > Other Views > List do data object. A criada pela UI (`Lista de Estados`) **aparece**. Causa não determinada. Passo manual da lista: relato do operador (abrir o objeto, UX, Other Views, List, Create).
  - **Diferença lida (`get-rule` full, `RULE-UI-VIEW BRC-CORE-UIPAGES PAIS #20261115T132516.585 GMT` x `RULE-UI-VIEW BRC-CORE-UIPAGES LISTADEESTADOS #20261115T123819.011 GMT`, ambas em `Core_Branch_LOCAL002` 01-01-01):**
  - **Iguais:** `pxObjClass` Rule-UI-View; `pxUpdateOperator` operador; `pxViewType` casetypelist; `pyBaseRule` false; `pyClassName` BRC-Core-UIPages; `pyDescription` (igual); `pyRuleAvailable` Yes; `pyRuleSet` e `pyRuleSetVersion`; `pyTemplateName` ListView; `pyValueChanged` false. No `pyJsonConfig`, ambas têm `personalization`, `grouping`, `globalSearch`, `reorderFields`, `toggleFieldVisibility` = true e preset `P_Default` (Table).
  - **Só em `ListaDeEstados` (ausente em `Pais`):** `pxContextMetadata`, `pxViewMetadata`, `pxDependencies`, `pxSecurityData`, `pyHasViewDivergedFromSection` = "true", `pySortDateCircumWithinRSMajor`, `pzIndexCount`, `pyPagesAndClasses` (Embed-PagesAndClasses). No `pyJsonConfig`: `personalizationId` e colunas de texto no preset (`pyLabel`, `pyRouteToWorkbasket`, `Pais:pyLabel`).
  - **Só em `Pais` (ausente em `ListaDeEstados`):** no `pyJsonConfig`, `showDynamicFields` = true e a coluna de referência `pyPrimaryFields` (rótulo "Primary fields") no preset.
  - **Valores diferentes:** `pyLabel` "Pais List" x "Lista de Estados"; `pyRuleName` Pais x ListaDeEstados; `pyLocalizationReference` `BRC-CORE-UIPAGES!PAGE!PAIS` x `BRC-CORE-UIPAGES!PAGE!LISTADEESTADOS`; `referenceList` `D_PaísList` x `D_EstadoList`; `caseTypeReference` `BRC-Core-Data-Pais` x `BRC-Core-Data-Estado`; `title` "@L Pais List" x "@L Lista de Estados"; `pzChecksum` e `pzInsKey` (chaves diferentes).
  - **Não exposto em nenhuma das duas leituras:** `pxCreateDateTime`, `pxCreateOperator`, `pxCreateOpName`, `pxCreateSystemID`. Não sei se existem na regra.
  - **Correção:** a ressalva anterior dizia que a `Pais` não tinha `personalization`, `grouping`, `globalSearch`, `reorderFields`, `toggleFieldVisibility` e `showDynamicFields`. Essa ressalva estava errada: a `Pais` tem os cinco primeiros e `showDynamicFields`. A diferença real está nos campos acima.
  - **Não corrigido:** nenhuma das duas regras foi alterada. A causa de a `Pais` não aparecer em Other Views > List não está determinada pela leitura.
- **(iii) Valor do toggle `DataObjectInsights`:** relato do operador: sem permissão (403). O valor não foi lido. A leitura da toggle está na receita.

## Experimentos pendentes: reduzir passos manuais no Data Designer

Origem: teste ponta a ponta LOCAL001 (2026-11). Hoje estes passos são manuais (ver `context/data-object-playbook.md`). Cada experimento roda **numa branch descartável**, lê de volta as regras e compara regra a regra com o que a tela gera. Resultado (aceito ou recusado) vira entrada em `knowledge/` e atualização do playbook.

| # | Experimento | Pergunta | Como validar | Estado |
|---|---|---|---|---|
| E1 | Criar `Rule-Obj-Association` por `create-rule` | O MCP tem builder para association? Dá para reproduzir a que o campo Data Reference gera? | Copiar o payload da association gerada (ex.: Estado → País) para uma relação equivalente em branch descartável; ler de volta; comparar | pendente |
| E2 | Criar o campo Data Reference por regra (propriedade, association, data page de lookup, view) | O conjunto gerado pela tela é reproduzível por regras de forma equivalente? | Mesma comparação do E1 com a propriedade e a view | pendente (depende do E1) |
| E3 | Registrar a classe como data object por `create-rule` (`Rule-DataObject`, "Rule for DataObject") | O tipo é aceito pelo `create-rule`? Evita o passo manual de adoção? | Ler a regra gerada na adoção; tentar criar equivalente para outra classe de teste; conferir que aparece em Data Objects | pendente |
| E4 | Configure source por regras (data pages, report definition, ação `Create`, bindings) | Uma fonte montada à mão fica equivalente para o App Studio? A tabela dedicada é provisionada? | Montar para uma classe de teste, abrir no Data Designer, criar um registro e listar | pendente |
| E5 | Verificar Declare Expression com parâmetro (R20, R25, R30 do plano) | Funciona e é testável por PegaUnit? | PU10, PU12 e PU15 do plano | em andamento no plano |
| E9 | Criar o CR por `create-case` (`PegaAccel-GenAI-ChangeRequest`) e, no assignment "Capture Change Request", informar o `pyBranchID` por `perform-action`. O flow `pzChangeRequestIntake_Flow` cria a branch pela activity `pzCreateBranchForGenAI`. A data page `D_pxCreateBranchAndAddToTopApplication` **não** é usada: muda a preferência de branch do operador (KI-029) | A branch nasce com o ID informado no intake? O `pyBranchID` informado é o que vale, ou a preferência de branch do operador o sobrescreve? | Precisa de "sim" explícito do mantenedor, em cada caso, informando o ID. Só em ambiente descartável. Não executar sem o "sim". Caso de referência: PEGAACCEL PXC-6 (2026-11-16): `create-case` criou com `pyBranchID` = LOCAL002 pré-preenchido pela preferência; ver `mcp-limitations.md`, "Criação de branch (caminho oficial)" | **validado** (2026-11-16, PXC-6, LOCAL003): o `perform-action` em `pyCaptureChangeRequest` com `pyBranchID` = LOCAL003 foi aceito; o registro `RULE-RULESET-BRANCH LOCAL003` foi criado e anexado à Core. O ruleset `Core_Branch_LOCAL003` nasce na primeira escrita de regra: foi criado em 16:28:38, mesmo com a chamada `create-rule` falhando (ausente às 16:25); o intake não o cria. Preferência limpa na execução. Ver `mcp-limitations.md`, seções 9 e 13 |
| E8 | Investigar, com fonte oficial, por que o fluxo "Data Object Authoring" (agente interno) não aparece no MCP e o que ele cobre. Escopo declarado pelo agente interno: "scalar fields only, not for connecting to an API, modifying an existing data object, or configuring identifiers" (não verificado por leitura nossa). O fluxo **não cobre referência nem identificadores** e **não é solução para o harness** | Perguntas: (a) por que o fluxo não aparece em `list-available-authoring-workflows`; (b) quem alimenta o toggle `EnableDataObjectVibeAuthoringInBranch`; (c) quais privilégios ou papéis o fluxo exige; (d) por que a lista de tipos aceitos inclui `reference` se o escopo diz "scalar fields only" | Fontes: documentação oficial e suporte, com link e trecho, e resposta registrada do agente interno. Sem fonte, "não verificado" | pendente (sem fonte; fora do fluxo padrão do harness) |
| E7 | Com `Core 01-01-02` travado (decisão humana, fora do agente), criar uma propriedade pelo agente com `changeRequestID` e observar onde a etiqueta de Localization (`label pyFieldLabels`) cai: falha, branch ou base | Hipótese (não verificada): a escrita da etiqueta cai na base aberta (KI-029). Com a base travada, a escrita falha ou vai para a branch? | Travar a base só em ambiente descartável e por decisão da pessoa. Criar uma propriedade; ler a chave da Localization antes e depois; ler a propriedade criada e `pyRuleSet`. Registrar no KI-029 e no playbook | pendente (depende de travar base em ambiente descartável) |
| E6 | Definir uma chave de negócio pelo toggle do Data Designer (Identifier desligado, propriedade escolhida na tela), e não por `update-rule` em `pyKeyDefList` | A referência para essa classe fica mapeada a uma coluna (Settings → Database information)? Hipótese a testar: a chave definida por `update-rule` pode ser a causa de a referência para País não ter ficado mapeada | Classe descartável em branch descartável; chave pela tela; referência de outra classe apontando para ela; checar o mapeamento em Settings → Database information; ler de volta `pyKeyDefList`, `pyAutogeneratedKey` e a propriedade de referência | pendente (depende da branch de teste) |

Critério para adotar um experimento no fluxo padrão: resultado equivalente ao da tela, comprovado por leitura e por um teste de uso (criar e listar um registro), sem escrita fora da branch.

## Backlog de harness (levantado na rodada e2e de 2026-11-16, sem correção ainda)

Pontos incompletos ou contraditórios em skills e gates, registrados para decisão. Nada foi corrigido.

1. **Python: 3.9 x 3.11+.** A skill `pega-preflight` (2a) exige Python 3.11+ como obrigatório. `scripts/preflight-tools.sh` aceita 3.9 como "suficiente para os scripts". Decidir a regra única e alinhar script e skill.
2. **Origin do mantenedor.** O preflight marca `repo-somente-leitura` como falha obrigatória quando o origin é o oficial. O mantenedor decidiu seguir com o origin e o push (registrado na rodada). Proposta, não aplicada: o preflight reconhecer o mantenedor como exceção documentada, sem remover a proteção para as demais pessoas.
3. **Mapeamento de versão de ruleset.** A skill manda ler `RULE-RULESET-VERSION CORE 01-01-02`, mas a pilha da aplicação lista `Core:01-01`. A skill não diz como mapear a entrada da pilha para a versão. Definir a regra de mapeamento.
4. **ID da história ausente.** `pega-speckit-flow` não diz o que fazer quando não há ID. O `speckit-specify` numera a pasta sozinho (001), o que pode ser lido como ID. Definir o tratamento para pedido direto (nome curto e número do Spec Kit, sem ID de história).
5. **Branch git e persistência do script.** `create-new-feature.sh` não cria branch git (verificado: nenhum comando git no script). O `speckit-specify` manda gravar `.specify/feature.json`, e o script também grava por padrão. Na rodada, usou-se `SPECIFY_FEATURE_NO_PERSIST=1` para limitar a escrita à pasta da spec. Decidir se a branch é criada pela skill (a partir da main, por decisão do mantenedor) e se `feature.json` é obrigatório.
6. **Relação entre data objects.** A receita principal cria o data object, mas não cria referência entre data objects (Estado → País, Cidade → Estado). A spec da rodada deixou isso como pergunta do plano. Decidir o caminho (tela do Data Designer com verificação da regra gerada, ou outro caminho verificado pelo MCP).

### Desvios de fase observados na feature País, Estado e Cidade (2026-11-16, sem correção ainda)

7. **Clarify pulado.** O mantenedor respondeu as perguntas em aberto antes do `speckit-clarify`. O fluxo do harness manda rodar o clarify. Decidir se a resposta direta do mantenedor substitui o clarify ou se o comando deve rodar sempre.
8. **Checklist antes do plano.** `check-prerequisites.sh --json --template checklist-template` exige `plan.md`. Rodou-se com `--paths-only`. A ordem do fluxo (plan antes de checklist) não é a que o script exige. Decidir a ordem única e a forma de rodar o checklist antes do plano.
9. **Nome do checklist.** O mantenedor pediu `checklists/requirements.md`, nome reservado ao ciclo do specify e do clarify. Usado `checklists/qualidade.md`. Decidir a convenção de nome para checklists de revisão.
10. **Persistência do script.** `create-new-feature.sh` grava `.specify/feature.json` por padrão, e o `speckit-specify` manda gravar. Na feature, rodou-se com `SPECIFY_FEATURE_NO_PERSIST=1`. Decidir se a persistência é obrigatória e, se for, como registrar o desvio quando não for usada.

11. **Estado local do servidor MCP no preflight (2026-11-18).** O preflight deve ler o estado local do servidor Pega (`~/.infinity-rules-mcp/config.json` e a sessão OAuth em `.infinity-rules-mcp/oauth-session.json`) além das variáveis de ambiente. Motivo: a sessão de 2026-11-18 mostrou o processo com `PEGA_BASE_URL` em `<ambiente novo>`, enquanto o login abriu em `<ambiente anterior>`, porque o `config.json` local apontava para `<ambiente anterior>`. Decidir a ordem de precedência com fonte verificada e o que o preflight compara. Hipótese registrada, não verificada: `config.json` sobrepõe a variável de ambiente.
12. **Nova regra: perguntar o host em toda sessão.** Antes de qualquer chamada ao Pega em uma sessão nova, o agente pergunta à pessoa o host do ambiente e confere com `harness/local/env.local.yaml`. Antes da autenticação, informa o host do endereço de login. Se não bater, para. Regra definida pelo mantenedor (2026-11-18); a incorporar ao preflight e ao AGENTS.md.

- **Backlog (2026-11-16):** Confirmar em documentação oficial por que a grade de Records não mostra referências (data reference) como colunas, e se a inclusão de referência na grade depende de mecanismo específico (UI ou regra).

- **Backlog (2026-11-16, autonomia do harness para data objects e referências):**
  - Acionar `D_pxSetBranchDevelopmentPreferences` por `run-data-page` para o agente ligar a preferência de branch sozinho. **Não verificado** (a chamada e o efeito não foram testados).
  - Como o agente confere a tela (formulário, grade, views no UX, aba do Records Manager) e cria registros de exemplo sem a pessoa. **Não verificado**: não há ferramenta de escrita de registro confirmada nesta rodada.

## Etapa: ambiente com Blueprint e backlog (2026-11-17)

Próxima etapa, depois do ambiente limpo. Cada item diz o que existe no repositório e o que falta. Sem fonte no repositório, está marcado **não verificado**.

### 1. Preflight genérico

- **Pergunta a aplicação:** sim. `harness/skills/pega-preflight/SKILL.md`, passo 4 (2026-11-17): lista as aplicações com `list-available-applications` e pergunta à pessoa.
- **Cria `harness/local/env.local.yaml` se faltar:** regra única (2026-11-17), em `AGENTS.md` ("Começo de toda sessão") e `pega-preflight`, passo 2. O preflight pergunta uma vez (rótulo, host opcional, aplicação), mostra o conteúdo que vai gravar e só grava depois do "sim" da pessoa. Nunca credenciais. Execução real dessa regra: **não verificada** (ainda não rodou em ambiente limpo).
- **Modelo do arquivo:** `harness/local/env.example.yaml` (existe).

### 2. Linha de base do ambiente limpo

Relato da execução de 2026-11-17 (clone do commit `f1cb4eb` em diretório novo; não está registrado em arquivo):

- O clone **não contém** o harness sem commit: `pega-data-object`, `pega-data-reference`, `pega-changerequest-branch` e as decisões desta rodada não estavam lá.
- `harness/local/env.local.yaml` ausente. Checagem de rede pulada por causa disso.
- Identidade do git ausente (KI-019): falha obrigatória.
- Hook pre-push inativo (KI-023): aviso.
- Plugin `infinity-authoring@Pega` 0.2.2 instalado no perfil atual. Versão pública mais recente registrada em `harness/integrations/registry.yaml` (`latest_public_verified`, 2026-11-16).
- **Pendente:** gravar essa saída em arquivo, para a linha de base ficar versionada.

### 3. Importação do Blueprint pela UI

- **Não verificado.** Nenhum arquivo do repositório descreve a importação do Blueprint, e não há skill para isso.
- Nesta sessão, o conector "Pega Blueprint" aparece como não autenticado. Isso é do ambiente, não do repositório.

### 4. Releitura e comparação

- **Pendente.** Sem skill e sem roteiro. A forma da comparação (regra a regra, contra o que o Blueprint descreve) **não verificada**.

### 5. Intake de histórias do backlog

- `pega-intake-workbench` (`harness/skills/pega-intake-workbench/SKILL.md`): a descrição diz que lista e detalha User Stories por aplicação e etapa, somente leitura. O corpo está em **rascunho**: "O conteúdo final entra na Parte 4".
- `pega-intake-agile-studio` (`harness/skills/pega-intake-agile-studio/SKILL.md`): a descrição diz que cria e consulta work items, Goals e conversas. O corpo também está em **rascunho**.
- **Cobertura do backlog: não verificado.** As duas skills existem só como descrição. Não há procedimento que confirme a leitura de uma história real nem a criação de item no Agile Studio.

### 6. Mapa das famílias de regra (uma por vez)

Cada família vira skill ou limite documentado. Ordem: a que já tem fonte primeiro.

| # | Família | Estado no repositório | Vira | Fonte |
|---|---|---|---|---|
| 1 | Data object: classe, data pages, relatório, views automáticas, flow action, Insight e landing | Receita principal verificada na Core | Skill `pega-data-object` | `harness/context/data-object-playbook.md`, "Receita principal" |
| 2 | Referência entre data objects | Modelo Estado → País verificado; Produto → Seção com formulário relatado pelo mantenedor | Skill `pega-data-reference` | `harness/context/data-object-playbook.md`, "Referência Produto → Seção pelo agente" |
| 3 | Rótulos com acento (`update-rule`) | Aceitos e recusados observados na Core | Passo 4 de `pega-data-object` | `harness/context/data-object-playbook.md`, "Experimento de rótulos" |
| 4 | Branch e ChangeRequest | Intake verificado (E9) | Skill `pega-changerequest-branch` | `harness/ROADMAP.md`, E9 |
| 5 | View de lista (`Rule-UI-View`) | Lista criada pelo MCP não aparece em UX; causa não determinada | **Pendente** (sem skill) | Pendência (ii) acima |
| 6 | Insight e landing do Records Manager | `update-rule` recusa esses tipos; `create-rule` recusa Insight | Limite documentado | `harness/context/mcp-authoring-limits.md` |
| 7 | Portais (`WebPortal`, `DefaultMobile`, `PegaEmailManager`) e `pyRoutingTable` | Observados como cópias na branch | **Pendente** | `harness/context/data-object-playbook.md`, "Conjunto nativo" |
| 8 | Rule-Obj-Association | Necessidade **não verificada** (E1) | **Pendente** | E1 acima |
| 9 | Declare Expression com parâmetro | Em teste (E5) | **Pendente** | E5 acima |
| 10 | Activity | Só por exceção justificada | Limite documentado | `harness/context/pega-best-practices.md` |
| 11 | Testes PegaUnit | Skill `pega-unittest-authoring` existe; execução nesta etapa **não verificada** | Skill (a verificar) | `harness/skills/pega-unittest-authoring/SKILL.md` |
