# ADR-0007: data objects e referências criados pelo agente

- **Data:** 2026-11-16
- **Status:** aceita (decisão do mantenedor, quanto a referências; data objects pela receita verificada)

## Decisão

- **Data objects:** criados pelo agente pela receita principal (`create-case` com `Pega-Authoring-DataObject` sem content, depois `perform-action` em `pzCollectRuleDefaults`), na branch do CR.
- **Referências entre data objects:** sempre pelo agente, pela skill `pega-data-reference`. A pessoa não adiciona o campo pela UI. A verificação de formulário e de persistência continua com a pessoa, na UI.

## Motivo

O texto de `AGENTS.md` diz "criar a propriedade de referência e as views pela skill, não pedir à pessoa que adicione o campo pela UI". **Motivo adicional: não registrado.**

## Fonte

- `AGENTS.md`, linhas 30 (receita principal) e 34 (referências).
- `harness/skills/pega-data-reference/SKILL.md`.
- `harness/context/data-object-playbook.md`, "Receita principal".
