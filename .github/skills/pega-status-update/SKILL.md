---
name: pega-status-update
description: >-
  Atualiza o `specs/<id>/status.md` com fase, aprovações, ChangeRequest, regras e testes, e gera handoff entre sessões. Use ao fim de cada fase.
---

# pega-status-update

> Estado: rascunho (Parte 1). O conteúdo final entra na Parte 4.

**Fase:** Todas
**Entrada:** Estado atual da mudança
**Saída:** status.md atualizado

## Passos

1. Registrar a fase concluída e o artefato de saída.
2. Registrar aprovações com data e autor.
3. Gerar handoff compacto quando a sessão for encerrada.

## Limites

Não registrar aprovação que o humano não deu.

## Origem

Adaptar `pega-handoff` (Wicked).
