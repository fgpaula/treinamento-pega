---
name: pega-intake-agile-studio
description: >-
  Cria e consulta work items, Goals e conversas no Agile Studio. Use quando a origem for o Agile Studio e o MCP estiver disponível.
---

# pega-intake-agile-studio

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Fase 1
**Entrada:** ID do work item
**Saída:** Work item resumido com critérios de aceitação

## Passos

1. Verificar a disponibilidade do Agile Studio MCP; se indisponível, reportar e pedir os detalhes.
2. Ler o work item e o Goal relacionado.
3. Preservar o ID e os critérios de aceitação.

## Limites

Escrita no Agile Studio só com pedido explícito.

## Origem

Instalar o plugin `agile-studio` (Wicked); esta skill apenas roteia e define o contrato.
