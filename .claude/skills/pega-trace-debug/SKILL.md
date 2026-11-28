---
name: pega-trace-debug
description: >-
  Analisa arquivos de trace do Pega (XML) para diagnosticar comportamento de regras. Use ao depurar um caso ou uma regra.
---

# pega-trace-debug

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Suporte
**Entrada:** Arquivo de trace
**Saída:** Resumo do fluxo e das causas prováveis

## Passos

1. Ler o trace com a ferramenta apropriada.
2. Resumir sequência, erros e regras envolvidas.
3. Propor hipóteses sem alterar nada.

## Limites

Somente leitura.

## Origem

Adaptar `trace-analyzer` (Wicked).
