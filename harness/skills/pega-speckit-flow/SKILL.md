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
0.0. **Idioma dos artefatos da feature (antes de `speckit-specify`).** Pergunte uma vez, com AskUserQuestion ("Português", "English", "Outro"), em que idioma a pessoa quer `spec.md`, `plan.md`, checklists, `tasks.md` e o relatório do analyze, e registre em `status.md` (linha "Idioma dos artefatos"). Daí em diante use só esse idioma em tudo que gerar para a feature, e não pergunte de novo (nas retomadas, leia o `status.md`). O idioma da conversa segue o da pessoa e é independente. Não traduza nomes técnicos do Pega (classes, propriedades, rulesets), IDs nem termos que o Pega exibe em inglês. **Os rótulos estruturais do `status.md` e os títulos fixos da tabela de validação ficam em português** (os hooks leem esses textos); só o texto livre muda de idioma. Os templates do Spec Kit vêm em inglês: ao gerar em outro idioma, traduza também os cabeçalhos.
0.1. **Quando abrir spec nova (decisão do mantenedor, 2026-11-16).** Nova spec só quando o mantenedor pedir um novo contexto de negócio, ou quando o agente perceber mudança de contexto de negócio e sugerir. Pedido curto dentro do contexto atual (ex.: mais um data object do mesmo tema) mantém a spec e o plano ativos, atualizando-os se preciso. O "modo leve" foi descartado: não existe fluxo reduzido de spec.
1. Garantir que a constitution do Spec Kit é a do harness (gerada por `sync-harness`).
1a. **Discovery mínimo antes do clarify (somente leitura).** Depois do `speckit-specify` e antes do `speckit-clarify`, leia no Pega o que a história cita: se a classe ou o data object **já existe**, o nome completo, o ruleset e a camada onde está (se estiver em ruleset de branch, como `<APP>_Branch_<ID>`, diga qual), a lista de campos com o tipo de cada um, e os data objects de referência. Grave isso na spec (seção "Estado atual do Pega"). O que você não conseguiu ler vira "não verificado", nunca suposição. **Ao refazer uma spec, remova ou reescreva as clarificações antigas que a nova decisão contradiz** (a seção Clarifications não pode afirmar duas fontes de verdade diferentes). Se a classe já existe em uma branch, a pergunta "branch nova ou reutilizar?" é obrigatória, cita essa branch, e o clarify **não é dado como concluído** sem a resposta registrada em `status.md` (linha "Decisão de branch"). Ao refazer uma spec existente, a contagem de perguntas do clarify recomeça: as perguntas de sessões anteriores não consomem o limite desta. Não carregue skills de segurança nem leia regras em massa fora do que a história cita.
1b. **Validação humana do conteúdo da spec (quando a história mexe em objeto que já existe ou o Blueprint não é legível).** A spec inclui a seção "Tabela de validação" com uma linha por campo ou relação lido no Pega: nome, tipo, referência e fonte, mais as colunas "Decisão" (confirmado, sobra, ajustar) e "Observação". Abaixo dela, a lista "Falta incluir" (campos que o negócio espera e não existem). **Quem valida é uma pessoa de negócio ou técnica, nomeada**, comparando com o Blueprint ou com o que ela conhece do processo. O agente não preenche a coluna "Decisão" por conta própria e não usa o estado atual do Pega como se fosse o requisito. **A tabela tem exatamente estas colunas: Campo (nome técnico e rótulo), Tipo, Referência, Fonte, Decisão, Observação**, e a coluna Decisão fica **vazia** quando o agente a entrega. Se o chat for continuação de outro anterior, releia esta skill antes de refazer a spec (o chat antigo pode ter lido uma versão anterior). A spec só é aprovável quando todas as linhas têm decisão e o aprovador (nome e papel) está registrado em `status.md`. O agente nunca afirma que a lista está conforme o Blueprint se não o leu.
1c. **Decisão humana nova reabre o clarify.** Se a pessoa validar a spec com decisões que mudam requisitos (linhas "ajustar", itens em "Falta incluir", escopo novo), **rode `speckit-clarify` de novo sobre essas decisões, antes do discovery de plano e do plano**: alvo, cardinalidade, recuperação, exclusão e o que mais a decisão abrir. Uma pergunta por vez. Plano sem clarify registrado depois da última mudança de requisito na spec é inválido. Pedido explícito da pessoa de rodar o clarify não pode ser ignorado.
2. Executar na ordem: `speckit-specify`, `speckit-clarify`, `speckit-plan`, `speckit-checklist`, `speckit-tasks`, `speckit-analyze`.
3. Preservar o ID da história e os critérios de aceitação na spec.
4. **Portões humanos (`harness/gates/phase-gates.md`, seção "Portões humanos do Spec Kit").** Pare e peça a aprovação com `AskUserQuestion` em três pontos, registrando Quem e Data em `status.md` antes de seguir: **portão 1** ao fim de `speckit-specify` + `speckit-clarify` (libera `speckit-plan`); **portão 2** ao fim de `speckit-plan` + `speckit-checklist` (libera `speckit-tasks`); **portão 3** ao fim de `speckit-tasks` + `speckit-analyze` (libera qualquer escrita no Pega). Mostre o que revisar (a tabela de validação, o plano com "Existe hoje?", os achados do analyze) e onde está. Nunca aprove em nome da pessoa, nunca escreva seu próprio nome na coluna Quem e nunca presuma o "sim". Mudança de requisito depois do portão 1 reabre o clarify e invalida os portões seguintes. Cada achado do `speckit-analyze` precisa ser corrigido ou aceito por escrito antes do portão 3.
   **Ordem do discovery e dos portões:** as histórias irmãs dos objetos referenciados (skill `pega-discovery`, passo 10) e as decisões de escopo delas (depender, reutilizar ou incluir) são feitas e registradas na spec **antes do portão 1**. Se uma decisão de escopo ou de requisito aparecer depois de um portão aprovado, **o portão afetado e os seguintes ficam reabertos**: limpe Quem e Data deles em `status.md`, escreva "reaberto: <motivo>" e peça de novo. Nunca siga para a escrita no Pega com um portão 3 aprovado sobre escopo diferente do atual.
5. Atualizar `specs/<id>/status.md`.

## Retomada ("continuar a US-xx")

Ao retomar, leia `specs/<id>/status.md` e compare com os arquivos existentes. Diga a fase e o próximo portão, corrija o `status.md` se estiver defasado, e execute só o próximo passo da ordem acima. Não refaça o preflight (ver AGENTS.md, "Retomada") nem passos já concluídos. Se uma etapa já concluída foi invalidada (portão reaberto, requisito novo), volte exatamente a ela e diga por quê.

## Ordem do fluxo e achados do `speckit-analyze`

- A ordem `specify, clarify, plan, checklist, tasks, analyze` é obrigatória; rode `speckit-clarify` e `speckit-checklist` de verdade (não escreva o checklist à mão). O clarify só deixa de ser obrigatório se a pessoa pedir explicitamente para pulá-lo; nesse caso, registre o pedido e o motivo no `status.md`. Ler o Pega ou o Blueprint não substitui o clarify. **O clarify faz pelo menos uma pergunta de decisão de domínio** (o que a história faz com o estado atual, o que prevalece em divergência, obrigatoriedade, chave, validação). Pergunta cuja resposta é "o que o Blueprint diz" ou "qual é a fonte" não conta: se a fonte da lista de campos for uma pessoa, a lista é pedida e colada na spec. **Requisito que só remete à fonte** ("conforme o Blueprint") sem listar o conteúdo **reprova a spec**; se o agente não consegue ler o Blueprint, diga isso e peça a lista. O campo "Feature Branch" da spec fica vazio até o ChangeRequest existir (não usar a branch do repositório do harness). Nenhum plano é apresentado para aprovação antes do clarify concluído e registrado no `spec.md` (gate de clarify em `harness/gates/phase-gates.md`).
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
