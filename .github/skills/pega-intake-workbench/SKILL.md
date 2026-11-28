---
name: pega-intake-workbench
description: >-
  Lista e detalha User Stories do Pega Agile Workbench por aplicação e etapa, via Pega MCP, em consulta paginada e somente leitura. Use quando a origem for o Agile Workbench.
---

# pega-intake-workbench

> Estado: procedimento parcialmente verificado (2026-11-18, aplicação Proc, ambiente de teste). Marcas: **verificado** = observado nesta sessão; **relato do agente interno** = informado pela Pega, não confirmado; **não verificado** = não testado.

**Fase:** Fase 1
**Entrada:** Aplicação, ID da história (`US-NNNNN`) ou etapa
**Saída:** Lista ou detalhe da história com critérios de aceitação, feature e status

## Passos

0. **O intake parte do ID do backlog, não da opinião do modelo.** Se a pessoa não trouxe um ID, pergunte (AskUserQuestion) qual história do backlog do Blueprint usar; leia-a por ID com `get-case-details` (passo 2) e trabalhe só com o que foi lido. Não sugira nem invente história a partir do seu conhecimento do tipo de aplicação.

1. **Confirmar a aplicação-alvo.** Verificado: `list-available-applications` mostra a aplicação atual e as disponíveis; a troca de contexto exige declaração (ver `pega-preflight`).

2. **Ler uma história por ID.** Verificado: `get-case-details` com `{"pzInsKey": "PEGA-AGILE-WORK <ID>"}` (ex.: `<ID>` = `US-NNNNN`). Campos úteis: `pyID`, `pyLabel`, `pyDescription`, `pyStatusWork`, `pyFeatureID`, `pyUserStoryAcceptanceCriteria` (lista de critérios com `pyCriteria`), `pxApplication`, `pyProductVersion`, `pyFlowName` (sempre `pyStartCase` nas histórias lidas). Não há campo de case type na história.

3. **Listar histórias (paginada, sem filtro no servidor).** Verificado: `list-cases` com `{"objClass": "Pega-Agile-Work-UserStory", "pageSize": 50, "pageNumber": N}`. Parâmetros aceitos: só esses três. Sem ordenação, sem filtro e sem ponto de partida. A listagem é **incompleta**: histórias existentes podem não aparecer (uma história conhecida, lida por ID, não apareceu em 21 páginas). Não usar como inventário completo.

4. **Listar pelo Workbench (relato do agente interno).** Relato, não verificado de ponta a ponta: a data page `D_pxWorkBenchUserStories` (ruleset Pega-Comp-GenAI 01-01-18, classe `Pega-Agile-Work-UserStory`) lista as histórias do Workbench com `pageNumber` e `pageSize`, sem filtro por feature, e preenche `pyFeatureID`, `pyFeatureName` e `pyFeatureBreadCrumb`. Verificado nesta sessão pelo código das regras:
   - `D_pxWorkBenchUserStories`: fonte `pzFetchWorkBenchUserStories` (sempre), parâmetros `pageNumber` e `pageSize`, pós-atividade `pzPopulateUserstoryDetails`.
   - `pzFetchWorkBenchUserStories`: pagina pelo report via `pxRetrieveReportData`; padrões `pageNumber` = 1 e `pageSize` = 50.
   - `pzPopulateUserstoryDetails`: para cada linha, abre a história pelo `pzInsKey` e busca `pyFeatureID` em `D_pzFeatureInventory[Scope:"Current"].pxResults`; copia `pyFeatureBreadCrumb` e `pyFeatureCategory` da linha achada; `pyFeatureName` = texto antes do primeiro `>` do breadcrumb.
   - Chamada verificada: `run-data-page` com `dataPage: "D_pxWorkBenchUserStories"`, `dataPageType: "list"`, `payload` com `{"dataViewParameters": {}, "query": {"select": [{"field": "pyID"}, {"field": "pyLabel"}, {"field": "pyFeatureID"}, {"field": "pyFeatureName"}, {"field": "pyStatusWork"}, {"field": "pxCurrentStageLabel"}]}, "paging": {"pageNumber": 1, "pageSize": 100}}`. **Paginação vai em `paging`, nunca dentro de `dataViewParameters`** (reteste de 26/11: com `pageNumber`/`pageSize` em `dataViewParameters` e `includeTotalCount` a chamada devolveu 422 `Error_Request_Validation_Extra_Parameters`; com `paging` funcionou e devolveu 101 histórias, incluindo `pyID`, `pyLabel`, `pyStatusWork` e os critérios de aceitação). A data page **ignora `select` e filtros** (`isQueryable: false`): devolve o registro inteiro de cada história, com os critérios de aceitação, então a resposta é longa; leia uma vez e guarde o que precisa. Anote também `pyFeatureID` e `pyFeatureName`: as histórias da mesma feature compartilham o `pyFeatureID`. `pyFeatureCategory` é a categoria da **feature**, copiada para a história por lookup em `D_pzFeatureInventory`; vem vazia quando o lookup falha, então **não serve de filtro** (a tag DATA/WORKFLOWS da tela é da feature). A data page ignora `paging`: devolve todos os registros (101) mesmo com `pageSize` 100, e a página 2 repete a 1; use `resultCount` para conferir. Resultado: 64 registros; `pyFeatureBreadCrumb` preenchido em 54; `pyFeatureName` preenchido em 25.
   - Resultado acima: o nome da feature é o **nível superior** do breadcrumb (ex.: breadcrumb "Inclusão de adicional no cartão > Validação do titular" gera o nome "Inclusão de adicional no cartão"). Não é o nome da subfeature.
   - Não verificado: por que `pyFeatureName` ficou vazio em 29 de 54 registros com breadcrumb preenchido.
   - Não verificado: por que histórias com `pyFeatureID` preenchido têm breadcrumb vazio (histórias de uma mesma feature, com ID preenchido e breadcrumb vazio).
   - Não verificado: se a contagem de 64 é o total da aplicação ou só o que a data page devolve; `includeTotalCount` não trouxe campo de total separado.

5. **Acesso a data views.** Verificado: `run-data-page` e `get-data-view-metadata` em `D_pzUserStoryList` retornaram 403 `Error_No_Data_View_Access` para o operador. A permissão é por data view; não tentar contornar. Pedir ao administrador a permissão de data view quando necessário.

6. **Nome da feature a partir de `pyFeatureID`.** Lido nas regras: a resolução é feita por `D_pzFeatureInventory` (`Scope:"Current"`), dentro de `pzPopulateUserstoryDetails`. Não verificado por consulta direta: a data page `D_pzFeatureInventory` não foi acessada pelo operador. A classe de `D_pzFeatureList` é `Data-Application-Feature`, mas não foi executada.

7. **Estrutura das histórias do Blueprint (verificado pela leitura de histórias por ID).** Quatro histórias por case type (exemplo: "Configure Data Model", "Configure UX", "Configure SLA" e "Create REST services" com o mesmo sufixo do case type). "Configure step - <passo>" por passo do case type. Acesso por persona: "Configure Case Access for <persona>" e "Configure Data Access for <persona>". Critérios de aceitação de 2 a 9 por história, todos com `pySelected = false` na leitura. Status `New` na maioria; `Open-Review` nas de modelo de dados e de acesso.

8. **Sem tocar em regra.** Esta skill só lê. Não criar, alterar ou apagar história, nem regra.

## Limites

- Somente leitura. O Workbench não é o Agile Studio.
- Não usar listagem de regras (`list-rules`) para achar histórias.
- Não gravar, na skill, IDs de histórias, nomes de ambiente ou hosts; usar placeholders como `<ID>`, `<APP>` e `<PERSONA>`.
- A listagem por `list-cases` é incompleta; para inventário, combinar com a data page do Workbench (passo 4) quando permitido, e confirmar por leitura por ID.

## Origem

Migrar `agile-workbench-backlog` do brc_pega_sdd. Relato do agente interno da Pega (passo 4 e passo 6) registrado a confirmar.
