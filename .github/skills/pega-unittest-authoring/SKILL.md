---
name: pega-unittest-authoring
description: >-
  Cria e executa casos de PegaUnit para cada tipo de regra autorada que o PegaUnit suporte. Use depois do authoring e antes de submeter o ChangeRequest.
---

# pega-unittest-authoring

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Fase 6
**Entrada:** Regras autoradas
**Saída:** Testes criados e executados, com resultado

## Passos

1. Identificar os tipos de regra suportados pelo PegaUnit.
2. Criar um caso por regra.
3. Executar e registrar o resultado.
4. Se algo não puder ser criado ou executado, parar e reportar.

## Limites

Não confundir com testes Java do core da plataforma.

## Origem

Novo (o Wicked só traz testes Java do core).
