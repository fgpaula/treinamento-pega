# ADR-0004: nome sem acento, rótulo com acento

- **Data:** 2026-11-16
- **Status:** aceita (regra do mantenedor)

## Decisão

Nome de classe, data page e propriedade nunca levam acento. O rótulo que a pessoa vê leva acento ("Região"). Na receita, o `create-case` recebe o rótulo sem acento; o rótulo com acento é ajustado depois, com `update-rule` em uma regra por vez, onde o tipo aceita.

## Motivo

O texto da skill registra "Regra do mantenedor (2026-11-16)", sem o motivo. **Motivo: não registrado no repositório.**

## Consequências observadas

- Tipos recusados por `update-rule` (Rule-DataObject, Insight, landing do Records Manager) ficam sem acento nas camadas que o MCP não altera (observado na Core).

## Fonte

- `harness/skills/pega-data-object/SKILL.md`, passo 0 e passo 4.
- `harness/context/data-object-playbook.md`, "Região e Município" ("Decisão do mantenedor").
