# KI-039: MCP de authoring não inicializa em 60 s na partida a frio (parece erro de login, mas não é)

- **Status:** resolvido (espera e repetição)
- **Aplica-se a:** Copilot no VS Code, plugin público `infinity-authoring` (jar Java)
- **Fase:** preflight
- **Observado em:** 2026-11-28 (run da US-16025 na VM Windows)

## Assinatura

- `MCP server 'pega-infinity-authoring': failed to initialize MCP client: MCP lifecycle negotiation did not complete within 60000 ms; last stderr: [infinity-authoring] Starting Java server (infinity-rules-mcp.jar).`
- Diferente do KI-002: não há timeout de callback nem navegador pedindo login.

## Causa

O servidor Java demora a subir na primeira chamada depois de o ambiente (VM restaurada, cache frio, antivírus) ser aberto; o cliente desiste em 60 s. O servidor continua subindo e responde depois. Neste run, a chamada seguinte (minutos depois) já veio autenticada e com a aplicação GestaoEv. Nenhum login manual era necessário.

## Diagnóstico (nível A, somente leitura)

- Ler o stderr: `Starting Java server` e nada depois = ainda subindo.
- `Get-Process java` mostra o processo, sem precisar iniciar outro.

## Correção

- **A (sozinho):** esperar cerca de 60 s e repetir a mesma chamada, até 3 vezes.
- **B (com o sim da pessoa):** `Ctrl+Shift+P` > `MCP: List Servers` > `pega-infinity-authoring` > Restart ou Show Output.
- **C (só humano):** reiniciar o VS Code, se o B falhar.

## Prevenção

Não iniciar o servidor por `npx` à mão (cria um segundo processo Java), não abrir o login do Pega no navegador por este erro e não declarar o preflight bloqueado antes das tentativas. No treinamento, abrir o VS Code e disparar uma chamada de leitura alguns minutos antes de começar.

## Verificação

`list-available-applications` devolve `currentApplication`.
