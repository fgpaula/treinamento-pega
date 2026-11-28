# ADR-0009: perguntar o host do ambiente em toda sessão nova

- **Data:** 2026-11-18
- **Status:** aceita

## Decisão

Antes de qualquer chamada ao Pega em uma sessão nova, o agente pergunta à pessoa o host do ambiente e confere com o `host` de `harness/local/env.local.yaml`. Se não bater, para. Antes da autenticação, informa o host do endereço de login.

## Motivo

Em 2026-11-18, o servidor 0.2.2 lia `config.json` local apontando para `<ambiente anterior>`, enquanto a variável de ambiente e o `env.local.yaml` diziam `<ambiente novo>`. O login abriu no host errado. Ler o arquivo local não bastou: a pessoa precisa confirmar o host na sessão. Hipótese, não verificada: `config.json` sobrepõe `PEGA_BASE_URL` (ROADMAP, backlog item 11).

## Fonte

- `AGENTS.md`, "Começo de toda sessão" (bloco de ADR-0009).
- `harness/skills/pega-preflight/SKILL.md`, passo 1a.
- `harness/ROADMAP.md`, backlog item 12.

## Limite

Não substitui a verificação do estado local do servidor MCP (backlog item 11). A pergunta é feita com AskUserQuestion (ADR-0010).
