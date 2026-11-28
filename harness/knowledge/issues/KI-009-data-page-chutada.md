# KI-009: `Error_Data_View_Not_Found` ao chamar uma data page adivinhada

- **Status:** resolvido
- **Aplica-se a:** Pega MCP (`run-data-page`)
- **Fase:** discovery
- **Observado em:** 2026-11

## Assinatura
`run-data-page` retorna 404 `Error_Data_View_Not_Found`.

## Causa
O nome da data page foi suposto (ex.: `D_pxGetSystemInfo`) e não existe no ambiente.

## Correção
- **A (sozinho):** descobrir nomes reais antes de chamar, com `list-rules`, `search-rules` ou `get-data-view-metadata`. Nunca tentar vários nomes por tentativa e erro.

## Prevenção
Regra de discovery: só chamar `run-data-page` com um nome encontrado por busca.

## Verificação
A chamada retorna dados.
