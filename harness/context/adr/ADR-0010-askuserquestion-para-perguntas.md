# ADR-0010: perguntas à pessoa com AskUserQuestion

- **Data:** 2026-11-18
- **Status:** aceita

## Decisão

Toda pergunta à pessoa (host e rótulo do ambiente, aplicação, branch nova ou reutilizar, ID de história, sim/não de gates) usa a ferramenta AskUserQuestion, com opções e a saída "Outro" para texto livre. Uma pergunta por vez, sempre que possível. Em cliente sem essa ferramenta, perguntar em texto.

## Motivo

Mantenedor, 2026-11-18. Perguntas em texto livre se perdem na conversa e aceitam respostas ambíguas. Opções fixas, com "Outro" para o caso raro, dão uma resposta objetiva para cada decisão.

## Fonte

- `AGENTS.md`, "Começo de toda sessão" (bloco de ADR-0010).
- `harness/skills/pega-preflight/SKILL.md`, passo 1b.

## Limite

Vale para perguntas à pessoa. Não vale para o próprio agente decidir ou para registros de logs.
