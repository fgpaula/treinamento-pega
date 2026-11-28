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
4. Parar ao terminar; não submeter sem os testes.

## Específico de ChangeRequest

- O `pyBranchID` das escritas é o do CR aprovado em Open-Authoring. Escrita fora dessa branch é parada.
- A preferência de branch da pessoa tem precedência sobre o `pyBranchID` informado. Antes de cada escrita, conferir que a preferência está na branch do CR.
- O ruleset `<APP>_Branch_<ID>` nasce na primeira escrita de regra (padrão verificado só na Core; em outra aplicação é lido, não assumido). Antes dela, ausente é esperado; depois dela, a regra deve estar nele.

## Limites

Nunca escrever no ruleset base. Nunca aprovar nem fazer merge.

## Origem

Extrair do `pega-sdd-case-change` (brc_pega_sdd).
