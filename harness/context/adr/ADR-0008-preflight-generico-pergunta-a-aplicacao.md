# ADR-0008: preflight genérico, que pergunta a aplicação

- **Data:** 2026-11-17 (pedido de generalização do harness)
- **Status:** aceita

## Decisão

O preflight não assume uma aplicação. Ele lista as aplicações visíveis com `list-available-applications` e pergunta à pessoa qual usar, informando o access group. Nomes de ruleset de branch, classe-base e versão são lidos da aplicação escolhida, não fixados.

## Motivo

- `AGENTS.md`: "Nunca assumir o ambiente Pega: cada pessoa usa o seu."
- `AGENTS.md`, "Contexto de authoring": usar a aplicação do autor e do ChangeRequest.

## Fonte

- `harness/skills/pega-preflight/SKILL.md`, passo 4 e passos 2d, 2e e 4a.
- `harness/skills/pega-data-object/SKILL.md` e `pega-changerequest-branch/SKILL.md` (`<APP>`, `<classe-base>`).

## Limite

Quando o `env.local.yaml` falta, o preflight pergunta uma vez, mostra o conteúdo que vai gravar e grava só depois do "sim" da pessoa. Nunca credenciais (`AGENTS.md`, "Começo de toda sessão"; `pega-preflight`, passo 2).
