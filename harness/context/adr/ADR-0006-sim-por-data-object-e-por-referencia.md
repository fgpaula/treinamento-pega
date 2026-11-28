# ADR-0006: um "sim" por data object e um "sim" por referência

- **Data:** **não consta** no texto das skills. Registrado em `pega-data-object` e `pega-data-reference` (versão de 2026-11-16 da sessão).
- **Status:** aceita (registrada nas skills; a data da decisão não está no arquivo)

## Decisão

- **Data object:** um "sim" da pessoa antes do `create-case`, com o ID da branch informado. Esse "sim" cobre o `create-case`, o `perform-action` e os `update-rule` de rótulo da skill. Ao pedir, avisar a pessoa do que está autorizando.
- **Referência:** um "sim" por referência antes da primeira escrita, informando branch, propriedade (nome, classe de origem e data object de destino) e as duas views (`pyEdit` e `pyPrimaryFields`). Esse "sim" cobre a propriedade e as duas views; não há "sim" extra para as views.

## Motivo

O texto da skill de referência: "'Referências sempre pelo agente' define quem executa, não autoriza a escrita. Não dispensa este 'sim'." **Motivo: a própria skill; sem outra fonte.**

## Fonte

- `harness/skills/pega-data-object/SKILL.md`, "O que é da pessoa" (linhas 65 a 67).
- `harness/skills/pega-data-reference/SKILL.md`, "O que é da pessoa" (linhas 83 a 90).
