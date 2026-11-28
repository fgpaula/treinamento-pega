# Perguntas em aberto para a Pega

Perguntas sem resposta. **Nenhuma resposta foi inferida.** Onde houver pista observada, ela aparece como fato lido, não como explicação. Para cada pergunta, a fonte da resposta deve ser documentação oficial, suporte, fórum ou o agente interno da Pega, com link e trecho (`AGENTS.md`, "Dúvida técnica sobre o Pega"). Sem fonte, a resposta fica **não verificada**.

## 1. Suporte a `Pega-Authoring-*` por agentes externos

- **Pergunta:** o fluxo de autoria de data object (`Pega-Authoring-DataObject` e o fluxo "Data Object Authoring") é suportado para agentes externos, como o harness usa? Qual o escopo oficial?
- **Por que importa:** a receita principal depende do case type `Pega-Authoring-DataObject` (`harness/context/data-object-playbook.md`, "Receita principal").
- **Pista observada (fato lido):** o fluxo "Data Object Authoring" não aparece em `list-available-authoring-workflows`. O case type tem escopo declarado "scalar fields only, not for connecting to an API, modifying an existing data object, or configuring identifiers", mas a lista de tipos aceitos inclui `reference`. Fonte: `harness/context/mcp-limitations.md`, itens 3.3 e 3.4, e `harness/ROADMAP.md`, E8.
- **Perguntas da E8 ainda abertas:** (a) por que o fluxo não aparece na listagem; (b) quem alimenta o toggle `EnableDataObjectVibeAuthoringInBranch`; (c) quais privilégios ou papéis o fluxo exige; (d) por que a lista de tipos inclui `reference` se o escopo diz "scalar fields only".
- **Status:** sem resposta. **Não verificado.**

## 2. Por que a grade do Records Manager não mostra colunas de referência

- **Pergunta:** a grade de Records (`DataTableEditorReport`) mostra uma coluna para propriedade de referência (data reference)? Se não, o que controla isso: uma configuração de UI ou uma regra?
- **Por que importa:** Estado → País e Produto → Seção não aparecem como coluna na grade.
- **Pista observada (fato lido, 2026-11-15):** `pyListFields` e `pyUIFields` do relatório não listam a referência. Fonte: `harness/context/data-object-playbook.md`, seção "Referência e grade de Records".
- **Backlog (2026-11-16):** a documentação oficial ainda não foi consultada para isso. `harness/ROADMAP.md`, backlog de 2026-11-16.
- **Status:** sem resposta. **Motivo não verificado.**

## 3. Origem da diferença de acento na aba do Records Manager

- **Pergunta:** de onde vem o acento que a pessoa vê no rótulo da aba de Município, se as outras abas do mesmo landing não têm? O rótulo é lido de qual camada?
- **Por que importa:** o rótulo da aba é texto do `pyContent` da landing (`RULE-UI-VIEW-LANDINGPAGE`). O MCP não altera essa landing.
- **Pista observada (fato lido, sem escrita):** a localização (`@L`) não explica a diferença. Fonte: `harness/context/data-object-playbook.md`, seção "Localização (@L) e o rótulo da aba de Município".
- **Status:** sem resposta. **Causa não verificada.**

## 4. `Rule-Obj-Association` é necessária ou não?

- **Pergunta:** para uma referência entre data objects funcionar (formulário, persistência, lista), a `Rule-Obj-Association` gerada pela UI é obrigatória? Ou é só metadado?
- **Por que importa:** a UI gerou uma para Estado → País. O agente não cria uma para Cidade → Estado nem para Produto → Seção.
- **Pista observada (fato lido):** Estado → País tem `Rule-Obj-Association` com `pyAccessToClass` = `BRC-Core-Data-Pais` e join LEFT OUTER (`specs/001` do backup, 2026-11-15). Produto → Seção não tem (`harness/context/data-object-playbook.md`, "Referência Produto → Seção pelo agente"). A relatada persistência de Produto → Seção foi confirmada pelo mantenedor sem a association.
- **Relação com E1:** `harness/ROADMAP.md`, E1 (criar a association por `create-rule`).
- **Status:** sem resposta. **Não verificado** se é necessária.

## 5. Criação de branch por agente externo

- **Pergunta:** a Pega suporta que um agente externo crie a branch de authoring pelo intake do ChangeRequest (`perform-action` em `pyCaptureChangeRequest` com o `pyBranchID`)? Essa é a forma recomendada, ou há outra?
- **Por que importa:** a branch é criada no intake, e a preferência de branch do operador tem precedência sobre o `pyBranchID` informado. No PXC-6, o CR manteve a branch da preferência (LOCAL002) em vez da informada (LOCAL003), segundo a instrução de seleção; o registro gravou LOCAL003.
- **Pista observada (fato lido):** E9 foi validado no PXC-6, mas o registro de branch ficou com divergência na instrução de seleção (`harness/knowledge/issues/KI-032-pyBranchID-diverge-notas-de-selecao.md`). O ruleset da branch nasce na primeira escrita, não no intake.
- **Regra atual do harness:** o agente não cria registro de branch por conta própria; só pelo intake do CR, com "sim" por caso (`AGENTS.md`, passo 5).
- **Status:** sem resposta. **Não verificado** se o caminho é o recomendado pela Pega.
