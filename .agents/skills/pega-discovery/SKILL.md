---
name: pega-discovery
description: >-
  Mapeia a aplicação-alvo no runtime Pega, somente leitura: objetos, regras relacionadas, rulesets e convenções. Use depois da spec e antes do plano de authoring.
---

# pega-discovery

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Fase 3
**Entrada:** Spec aprovada
**Saída:** Mapa de objetos e regras afetadas, com versão e aplicação confirmadas

## Passos

1. Confirmar aplicação e versão.
2. Carregar as skills de runtime aplicáveis.
3. Consultar objetos e regras relevantes por MCP.
4. Registrar o que foi observado, sem inferir estado a partir de arquivos locais.

## Limites

Somente leitura.

## Origem

Extrair do `pega-sdd-case-change` (brc_pega_sdd).
