---
name: pega-changerequest-review-pack
description: >-
  Monta o resumo do ChangeRequest para a revisão humana: história de origem, regras alteradas, testes e riscos. Use ao fim do authoring e dos testes.
---

# pega-changerequest-review-pack

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Fase 7
**Entrada:** ChangeRequest e resultados de teste
**Saída:** Resumo para decisão humana

## Passos

1. Reunir história, ChangeRequest, branch, regras e testes.
2. Acionar o revisor independente (`pega-reviewer`).
3. Listar riscos e pontos de atenção.
4. Entregar e parar; a decisão é do humano.

## Limites

Aprovação não faz merge automático.

## Origem

Adaptar `pr-final-review` e `code-review-loop` (Wicked).
