---
name: pega-speckit-flow
description: >-
  Conduz o ciclo do GitHub Spec Kit com os gates deste harness: constitution, specify, clarify, plan, checklist, tasks e analyze. Use quando uma mudança precisa de especificação, plano ou tarefas.
---

# pega-speckit-flow

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Fases 1 e 2
**Entrada:** História com ID e critérios de aceitação
**Saída:** spec.md, plan.md e tasks.md revisados em `specs/<id>/`

## Passos

0. **Gate de escolha de branch (antes de `speckit-specify`):** aplicar o gate de `harness/gates/phase-gates.md`, seção "Gate de escolha de branch". Sem a resposta "branch nova ou reutilizar?", não avance.
0.1. **Quando abrir spec nova (decisão do mantenedor, 2026-11-16).** Nova spec só quando o mantenedor pedir um novo contexto de negócio, ou quando o agente perceber mudança de contexto de negócio e sugerir. Pedido curto dentro do contexto atual (ex.: mais um data object do mesmo tema) mantém a spec e o plano ativos, atualizando-os se preciso. O "modo leve" foi descartado: não existe fluxo reduzido de spec.
1. Garantir que a constitution do Spec Kit é a do harness (gerada por `sync-harness`).
2. Executar na ordem: `speckit-specify`, `speckit-clarify`, `speckit-plan`, `speckit-checklist`, `speckit-tasks`, `speckit-analyze`.
3. Preservar o ID da história e os critérios de aceitação na spec.
4. Parar para revisão humana ao fim da spec e do plano.
5. Atualizar `specs/<id>/status.md`.

## Ordem do fluxo e achados do `speckit-analyze`

- A ordem `specify, clarify, plan, checklist, tasks, analyze` é obrigatória; rode `speckit-clarify` e `speckit-checklist` de verdade (não escreva o checklist à mão). O clarify só deixa de ser obrigatório se a pessoa pedir explicitamente para pulá-lo; nesse caso, registre o pedido e o motivo no `status.md`. Ler o Pega ou o Blueprint não substitui o clarify. Nenhum plano é apresentado para aprovação antes do clarify concluído e registrado no `spec.md` (gate de clarify em `harness/gates/phase-gates.md`).
- Depois do `speckit-analyze`, **você corrige sozinho** os achados dos artefatos locais (inconsistências, terminologia, rastreabilidade, testes sem tarefa, cabeçalhos) e reexecuta o `speckit-analyze` até não restar achado de severidade ALTA ou MÉDIA. Não peça permissão para consertar arquivos locais de `specs/`.
- **Perguntas de negócio no clarify, antes do plano** (ajuste de 2026-11-16): exclusão com filhos, obrigatoriedade de relação, unicidade de nome e outras regras de negócio que só a pessoa decide são perguntadas no `speckit-clarify`, por `AskUserQuestion`, com recomendação. O `plan.md` usa as respostas; não deixa a pergunta em aberto para depois da aprovação do plano. Se a pessoa não responder, a pergunta continua aberta no `spec.md` e o plano não é feito.
- Achados **técnicos** (qual gancho usar, se existe alternativa declarativa, forma de uma regra existente) você **resolve pesquisando**: `get-skill`, `list-skills`, discovery e `get-rule` somente leitura, conforme `pega-spec-to-authoring-plan`. Não devolva à pessoa uma pergunta que a pesquisa responde.
- Só leve à pessoa o que é decisão dela: produto, escopo, aceitação de risco (por exemplo, teste manual no lugar de PegaUnit) e qualquer escrita no Pega. Traga sempre com a sua recomendação e a evidência da pesquisa.

## Nada do ambiente nos artefatos

`spec.md`, `plan.md`, `tasks.md`, checklists e `status.md` ficam na pasta `specs/` local, fora do Git deste repositório; o harness guarda só o conhecimento reutilizável. Neles não entram host, URL de ambiente, clientId, tokens nem usuários. Para se referir ao ambiente, use o rótulo de `harness/local/env.local.yaml` ou "ambiente da pessoa". Antes de pedir a revisão de qualquer artefato, confira com `grep -rniE "https?://|\.pegademo|\.pegacloud" specs/<id>/` que nada sobrou.

## Teste de ferramentas (sem história real)

Quando o objetivo é só provar que o Spec Kit funciona no ambiente da pessoa, não deixe resíduo:

1. Prefira `create-new-feature.sh --dry-run --json` (não cria pasta nem branch).
2. Se precisar rodar `speckit-specify` de verdade, faça numa branch descartável (`git switch -c teste-speckit`) e, ao final, remova `specs/<id>/` e `.specify/feature.json`, volte para a branch anterior e apague a branch de teste, tudo mediante o "sim" da pessoa.
3. Nunca faça commit nem push de um teste. Confirme com `git status --short` que não sobrou nada.

## Limites

`speckit-implement` NÃO escreve regras Pega. Para regras, a implementação é o authoring via ChangeRequest (skill `pega-changerequest-authoring`). `speckit-implement` só se aplica a repositórios de código (ex.: Constellation).

Para CR e branch, chamar `pega-changerequest-branch` antes de qualquer escrita de authoring. Para data objects e referências entre eles, o plano não descreve o passo a passo: na fase de authoring, chamar as skills `pega-data-object` (criar data object) e `pega-data-reference` (criar referência de A para B). Elas apontam para o playbook por seção. Não duplicar o passo a passo no spec, no plan ou no tasks.

## Origem

Spec Kit 1.0.13 (já vendorizado em `.specify/` e `.github/skills/speckit-*`).
