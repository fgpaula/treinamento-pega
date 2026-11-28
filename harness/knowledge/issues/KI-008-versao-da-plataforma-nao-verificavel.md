# KI-008: a versão da plataforma (Infinity 26) não é verificável pelo MCP

- **Status:** contornado
- **Aplica-se a:** Pega MCP (versão do plugin 0.0.12 e 0.0.14 testadas)
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
Pedido de "confirmar a versão Infinity 26 pelo MCP"; `get-application` mostra só a versão da aplicação (`ProductVersion`); `PegaRULES 8` aparece como aplicação.

## Causa
Nenhuma ferramenta de leitura expõe o release da plataforma. `ProductVersion` e as versões de `list-available-applications` são das **aplicações**; `PegaRULES 8` é o versionamento da aplicação base, não o release.

## Diagnóstico (nível A)
Não insistir em chutar nomes de data pages (KI-009). Registrar como não verificável.

## Correção
- **A (sozinho):** no preflight, reportar a versão como **"declarada, não verificada"**, usando `infinity_version` de `harness/local/env.local.yaml`.
- **B (com o sim da pessoa):** se a pessoa não declarou, pedir uma vez e sugerir conferir em Help > About Pega no portal.

## Prevenção
O preflight nunca afirma "Infinity 26 confirmado pelo MCP".

## Verificação
O relatório do preflight mostra a versão com o rótulo "declarada".
