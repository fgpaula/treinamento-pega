---
name: pega-spec-to-authoring-plan
description: >-
  Converte spec, plano e tarefas aprovados do Spec Kit em um plano de authoring Pega: regras, tipos, caminho de authoring e testes PegaUnit previstos. Use depois da spec aprovada e do discovery.
---

# pega-spec-to-authoring-plan

**Fase:** Fase 4
**Entrada:** Spec aprovada e mapa do discovery
**Saída:** Plano de authoring para aprovação humana (`specs/<id>/authoring-plan.md`)

## Antes de começar

Antes de qualquer decisão de camada, aplicar o gate de camada de `harness/gates/phase-gates.md`. Se `harness/local/convencao-de-camadas.local.md` não existir, colher a convenção por AskUserQuestion, uma pergunta de cada vez, seguindo "Coleta da convenção de camadas". Se existir, ler, resumir e confirmar em um clique.

Leia `harness/context/pega-best-practices.md`. Ele define a escada de escolha do tipo de regra: **declarativo primeiro; Activity só por exceção justificada.**

## Passos

1. Ler `spec.md`, `plan.md` e `tasks.md`.
2. Cruzar com o mapa do discovery (o que já existe; convenções de nome e de classe da aplicação).
3. **Pesquisar sozinho, sem pedir à pessoa onde procurar.** Para cada requisito:
   a. carregue com `get-skill` as metodologias do runtime que se aplicam (`methodology-case-data-modeling` para data objects e modelo de dados; `methodology-rule-authoring` para criação de regras; `methodology-integration` para integrações), conforme `harness/context/runtime-skills.md`;
   b. busque no catálogo do runtime (`list-skills`) as **Rule Skills**, **References** e **Examples** do tipo de regra que você está considerando e leia as que se aplicam;
   c. procure no discovery (somente leitura) regras semelhantes já existentes na aplicação.
4. Para cada requisito, escolher o tipo de regra percorrendo a escada de `pega-best-practices.md` e registrar **o degrau em que parou**, citando a skill ou o exemplo que sustenta a escolha.
4. Listar cada regra a criar ou alterar, com tipo, nome, operação, requisito atendido e teste previsto, **e a coluna "Existe hoje? (ruleset/versão) e decisão"**, preenchida pelo gate de existência (`harness/gates/phase-gates.md`). Plano sem essa coluna não vai para aprovação. **Regra existente e igual ao confirmado entra como "existe, sem mudança" e não gera operação nem tarefa**; só criar ou alterar vira linha de authoring. **Se não sobrar nenhuma operação, o plano diz "sem authoring" e o fluxo termina com a evidência da leitura (sem CR e sem branch).**
5. Separar o que o agente cria do que é manual (ver `harness/context/mcp-authoring-limits.md` e `harness/context/data-object-playbook.md`) e marcar o teste manual correspondente.
   - **Data object:** na fase de authoring, chamar a skill `pega-data-object` (receita principal: `create-case` sem content + `perform-action` em `pzCollectRuleDefaults`, verificada em PXDO-2). O plano só registra quais data objects criar, na ordem de dependência.
   - **Referência entre data objects:** na fase de authoring, chamar a skill `pega-data-reference`. O plano registra origem, campo e alvo, e marca as ressalvas (grade de Records, Rule-Obj-Association, obrigatoriedade) como não verificadas.
   - **Fora dessas skills (não verificado ou manual):** valores de `pyDataType` além de "Text"; limpeza de regras e casos (sem ferramenta); validação por Validate (não coberta).
   - Key Parts e propriedades de definição continuam sendo decisão do plano; a ordem "classes prontas" do plano deixa de ser pré-requisito para a receita principal.
6. Se alguma regra for **Activity**, incluir a justificativa de três linhas (requisito que a exige, alternativas declarativas descartadas e por quê, como é testada e chamada) e destacá-la para o aprovador. Se não houver essa justificativa, o plano está incompleto.
7. Nada pode ficar "a definir": todo item tem tipo, mecanismo e teste definidos antes da aprovação. Se faltar informação, resolva com discovery somente leitura ou pergunte.
8. **Autorrevisão obrigatória antes de apresentar** (a pessoa não deve ter de pedir): confirme que (a) nenhum item está "a definir"; (b) toda regra traz o degrau da escada e a fonte; (c) toda Activity tem a justificativa de três linhas, ou foi trocada por alternativa declarativa; (d) tudo o que o MCP não cria está marcado como manual, com o teste manual; (e) nenhum host ou URL de ambiente aparece nos artefatos; (f) `plan.md`, `tasks.md` e `status.md` estão coerentes com o plano; (g) toda afirmação técnica sobre o Pega (comportamento de regra, campo, mapeamento, limite) tem fonte citada (documentação oficial, suporte, comunidade ou skill do catálogo do runtime) ou está marcada como **não verificada**; afirmação sem fonte não entra como decisão. Se algo falhar, corrija antes de apresentar.
9. Apontar riscos e dependências; apresentar e aguardar aprovação.

## Gate de camada

Antes de escolher o tipo de regra e de montar o plano, aplicar o gate de camada de `harness/gates/phase-gates.md` (leitura da pilha, objeto equivalente em camada inferior, decisão por objeto aprovada no plano, convenção perguntada por AskUserQuestion).

## Limites

Não escreve nada no Pega. O plano precisa ser aprovado antes da fase 5. Não coloque host ou URL do ambiente no plano (ver `pega-speckit-flow`).

## Origem

Novo; escada de decisão baseada em `harness/context/pega-best-practices.md`.

## Regras v0.3.2

1. **Colunas novas na tabela de escritas:** `Chave derivada` (classe e nome, usados na verificação, na criação e na releitura; item 76), `Risco` (baixo, individual ou proibido, ver `pega-changerequest-authoring`; item 73), `Depende de` e `Tipo` (lógica ou dado de ambiente; item 77), `Quando recalcula` (propriedade derivada ou cópia; item 82).
2. **Uma só aplicação dispensa a pergunta da convenção de camadas (itens 33 e 35).** Com uma única aplicação, a camada vem do ruleset da branch da mudança e nada se pergunta; a pergunta de `convencao-de-camadas.local.md` vale só com mais de uma aplicação. O host do ambiente é perguntado **uma vez por sessão** e gravado no `contexto.md`.
3. **Evidências em tabela dentro do plano** (fato, fonte, data, verificado); sem `research.md` separado (ver `pega-speckit-flow`, regra 2).
4. **Mais de 5 regras:** avise no portão 2 (item 41).
