# KI-025: plano de authoring usa Activity sem justificativa ou deixa itens "a definir"

- **Status:** resolvido
- **Aplica-se a:** todos os clientes
- **Fase:** plano de authoring
- **Observado em:** 2026-11

## Assinatura
`authoring-plan.md` com Rule-Obj-Activity para validação ou acesso a dados, itens "a definir", ou regras sem teste ou sem FR associado.

## Causa
O harness não trazia a diretriz de tipo de regra (as skills de fase eram rascunho). O agente improvisou com Activities, que em Pega moderno são exceção.

## Diagnóstico (nível A)
Ler o plano: cada regra deve indicar o degrau da escada de `harness/context/pega-best-practices.md` e a fonte; toda Activity deve ter a justificativa de três linhas.

## Correção
- **A (sozinho):** refazer o plano com a escada (Data Transform, When, decisão, Validate, função, data page, report definition antes de Activity), cortar regras sem FR, resolver os "a definir" por pesquisa (`get-skill`, `list-skills`, `get-rule`).
- **B (com o sim da pessoa):** aprovar uma Activity só como exceção justificada.

## Prevenção
`pega-best-practices.md`, skill `pega-spec-to-authoring-plan` (pesquisa autônoma, plano mínimo, autorrevisão) e gate da fase 4 em `phase-gates.md`.

## Verificação
O plano não tem item em aberto, e cada Activity tem a justificativa.
