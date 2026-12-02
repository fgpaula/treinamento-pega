---
name: pega-changerequest-authoring
description: >-
  Escreve regras Pega dentro de um ChangeRequest isolado, seguindo o plano aprovado, com notas incrementais. Use somente depois da aprovação explícita do plano.
---

# pega-changerequest-authoring

**Fase:** Fase 5
**Entrada:** Plano de authoring aprovado
**Saída:** Regras na branch do ChangeRequest (caso `PegaAccel-GenAI-ChangeRequest`) e notas do que foi feito

## Passos

1. Verificar que existe aprovação registrada em `status.md`.
2. Criar ou localizar o ChangeRequest e a branch: skill `pega-changerequest-branch` (gate de escolha de branch, ordem verificada, preferência confirmada pela pessoa). O ID da branch vem da história, nunca do nome de uma classe.
3. **Antes de cada regra, aplicar o gate de existência** (`harness/gates/phase-gates.md`, "Gate de existência"): `get-rule` na chave exata e busca por nome na pilha e nas branches. Se já existe, parar e perguntar (reutilizar, alterar com diff ou criar com outro nome). Escrever as regras do plano, uma a uma, com nota incremental. Data objects: skill `pega-data-object`. Referências entre data objects: skill `pega-data-reference`.
3a. **Escritas no Pega são sempre sequenciais e a cadeia para no primeiro erro.** Se uma escrita falhar, **não passe para o próximo item**: traga o texto exato do erro, leia o estado da branch com `list-rules` e relate (ver KI-038). Seguir para outro campo depois de um erro deixa a branch parcial e esconde o problema. **Escritas no Pega são sempre sequenciais.** `create-rule`, `copy-rule`, `update-rule`, `create-case` e `perform-action` rodam uma por vez, nunca em lote nem na mesma rodada de chamadas (o agrupamento em lote vale só para leituras). **A primeira escrita na branch roda sozinha**: depois dela, confirme com `list-rules` ou `get-rule` que a regra existe no ruleset `<APP>_Branch_<ID>` e só então faça a próxima. Na run de 2026-11-28, 19 `copy-rule` disparados juntos devolveram 12 vezes "Branch ruleset not candidate" e uma vez erro de `Rule-Obj-When`; 7 copiaram, o que deixou a branch parcial. **No primeiro "Branch ruleset not candidate", pare**: não repita em paralelo, consulte `search-skills` ("branch ruleset not candidate") e `get-skill` no catálogo do MCP, leia o estado da branch e só então retome, uma regra por vez.
4. Parar ao terminar; não submeter sem os testes.

## Específico de ChangeRequest

- O `pyBranchID` das escritas é o do CR aprovado em Open-Authoring. Escrita fora dessa branch é parada.
- A preferência de branch da pessoa tem precedência sobre o `pyBranchID` informado. Antes de cada escrita, conferir que a preferência está na branch do CR.
- O ruleset `<APP>_Branch_<ID>` nasce na primeira escrita de regra (padrão verificado só na Core; em outra aplicação é lido, não assumido). Antes dela, ausente é esperado; depois dela, a regra deve estar nele.

## Limites

Nunca escrever no ruleset base. Nunca aprovar nem fazer merge.

## Origem

Extrair do `pega-sdd-case-change` (brc_pega_sdd).

## Regras v0.3.2

1. **Aprovação por classe de risco (item 73).** O portão 3 aprova a lista de escritas **com a classe de cada uma** (coluna "Risco" do authoring-plan):
   - **Baixo:** criar regra nova na branch da mudança, com a chave derivada no plano e existência negativa verificada.
   - **Individual:** alterar regra existente (update-rule, copy-rule), objeto de outra história, primeiro uso de um tipo de regra no ambiente, referência entre data objects, qualquer coisa fora da lista aprovada.
   - **Proibido:** ruleset base.

   Modo em `harness/local/env.local.yaml`, `authoring.approval`: `tiered` (padrão quando a chave não existe) ou `each` (uma autorização por escrita, como em v0.3.1). Em `tiered`, depois do portão 3 peça **um** "sim" para o lote de baixo risco e execute em sequência, uma escrita por vez, nunca em paralelo: antes de cada escrita confira a chave e a existência negativa; depois, releia `full` e compare com o plano. **Pare no primeiro desvio** (chave diferente da esperada, retorno inesperado, existência positiva, regra fora da lista) e volte a pedir. Escritas de risco individual pedem "sim" próprio, uma a uma. A primeira escrita de cada sessão continua sozinha (passo 3a).
2. **Chave derivada uma vez (item 76).** Derive a chave (classe e nome) uma única vez, na coluna "Chave derivada" do plano; use a mesma string na verificação de existência, no create-rule e na releitura, e compare a chave devolvida pelo create-rule com a esperada. Diferença: pare e informe.
3. **create-rule de propriedade (item 67).** Rule-Obj-Property exige `pyLabel` no payload; inclua desde a primeira chamada.
4. **Referência e cópia (itens 49a, 54 e 66).** Ver `pega-data-reference` (campos de comportamento; referência criada pela UI pode sair como cópia).
5. **Dado de registro (itens 61 e 88).** O MCP não grava registro de data object. Tarefa que pede registro de exemplo é passo manual com valores exatos (ver `pega-speckit-flow`, regra 10). Computer use não é o padrão; só por pedido explícito da pessoa, que revoga "Always allow" depois.
6. **MCP parado (itens 5, 32 e 39).** Antes de culpar o MCP veja o estado: `Stopped` pede religar o servidor; partida a frio espera e repete (ver `pega-preflight`, regra v0.3.2).
