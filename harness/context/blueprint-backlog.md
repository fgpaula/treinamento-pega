# Backlog gerado pelo Blueprint: estrutura e mapeamento para o harness

Estado: 2026-11-18, ambiente de teste (aplicação Proc). Cada afirmação traz o estado: **verificado** (observado nesta sessão), **relato do agente interno** (informado pela Pega, não confirmado) ou **não verificado**. Não há IDs reais nem nomes de ambiente aqui; use placeholders.

## 1. Estrutura observada

**Verificado** (leitura por ID de histórias geradas por Blueprint, de uma feature de case type):

- **Quatro histórias de nível case type**, uma de cada tipo: `Configure UX - <Case>`, `Configure Data Model - <Case>`, `Configure SLA - <Case>` e `Create REST services - <Case>`. Os rótulos usam o nome do case type (`<Case>`).
- **Uma história por passo** (`Configure step - <passo>`), para cada passo do case type. Os nomes dos passos vêm do fluxo, por exemplo "Validar Titular", "Dados do cliente", "Resumo da oferta", "Notificação final". O rótulo antigo (`pyLabelOld`) guarda o nome original do passo, que pode ter número de sistema (ex.: "128. Informações pessoais KYC").
- **Histórias de acesso por persona**: `Configure Case Access for <Persona>` e `Configure Data Access for <Persona>`, uma de cada tipo por persona.
- **Agrupamento por sub-feature**: o `pyFeatureID` de cada história aponta para uma sub-feature do case type. O breadcrumb (`pyFeatureBreadCrumb`) tem a forma `<Feature> > <Sub-feature>`. Em um caso lido, quatro histórias com o mesmo `pyFeatureID` tinham o mesmo breadcrumb.
- **Conteúdo da descrição**: "Step Fields from Blueprint" (campos previstos no Blueprint) e "Step Notes" (notas de regra de negócio e serviços a usar). Histórias de persona trazem "Persona Description".
- **Critérios de aceitação**: de 2 a 9 por história. Os de passo de tela seguem um padrão de nove itens (layout, validações, edição opcional, read-only, obrigatórios, SLA, roteamento). Os de automação e de notificação trazem três (caminho de sucesso, caminho de falha e configuração). Todos vêm com `pySelected = false`.
- **Status**: `New` na maioria. `Open-Review` nas histórias de modelo de dados e de acesso. Em todas as lidas, a aplicação era `Proc 01.01.01`, criada por um operador do ambiente.
- **Ausente**: não há campo de case type na história. A ligação com o case type é só pelo rótulo e pela feature.
- **Prioridade e complexidade**: `pyPriority` (1 a 3) e `pyComplexity` (Low, Medium, High). Preenchidos.

**Relato do agente interno (não confirmado)**: a data page `D_pxWorkBenchUserStories` lista histórias do Workbench com `pyFeatureName` e `pyFeatureBreadCrumb` calculados (ver `harness/skills/pega-intake-workbench/SKILL.md`).

## 2. Mapeamento para famílias de regra do harness

A tabela liga cada tipo de história à família de regra que o harness trabalha. "Mapeado" é a proposta do harness; a confirmação depende de olhar a regra criada.

| Tipo de história | Família de regra | Estado |
|---|---|---|
| `Configure Data Model - <Case>` | classe, propriedades, data pages, views | mapeado; a receita de data object está em `data-object-playbook.md` (verificado na Core). |
| `Configure UX - <Case>` | views e portal (`Rule-UI-View`, landing pages, seções) | mapeado; criação de view de lista tem pendência (ROADMAP, pendência ii). |
| `Configure SLA - <Case>` | SLA (`Rule-Obj-ServiceLevel`) | mapeado; na branch BP-17, `list-rules` com `Rule-Obj-ServiceLevel` retornou zero regras (verificado). Não criei SLA ainda. |
| `Create REST services - <Case>` | serviço REST (`Rule-Service-REST` e relacionados) | **não verificado**: não criei nem li regra de serviço REST pela ferramenta. |
| `Configure step - <passo>` | flow e tarefas (`Rule-Obj-Flow`, `Rule-Obj-Activity` só por exceção) | mapeado; a receita de flows está verificada só em flows de intake de CR. |
| `Configure Case Access for <Persona>` | `Rule-Access-Role-Name`, privilégios, access group | **não verificado** pela ferramenta. |
| `Configure Data Access for <Persona>` | ACL de data page e acesso a dados | **não verificado**. |
| Persona (`Rule-Persona`) | persona | verificado: três personas na branch BP-17 (`Rule-Persona`). |

## 3. Regra de uso

- Antes de criar qualquer regra a partir de uma história, passar pelo gate de camada (`harness/gates/phase-gates.md`, "Gate de camada") e pela escada de `harness/context/pega-best-practices.md`.
- Uma história de passo não é uma regra: ela descreve um comportamento que pode ser uma tarefa de flow, um campo, uma regra declarativa ou nada, conforme o escopo. Decidir por passo, no plano.
- Ler a história inteira (`get-case-details`) antes de decidir. Não confiar só no rótulo.
- As histórias de acesso dependem de persona e de access group; a criação delas é tratada como **não verificada** até haver leitura e teste.

## 4. O que não está verificado

- Como o Blueprint grava o backlog além da aplicação e da classe `Pega-Agile-Work-UserStory` (não identifiquei o tipo de caso que o agrupa).
- Se as histórias de `Create REST services` geram regra de serviço ou só documentação.
- Se as histórias de acesso por persona geram regras de acesso ou só configuração manual.
- Se a listagem de histórias de um case type é completa (a listagem geral do servidor é incompleta; ver `pega-intake-workbench`).
