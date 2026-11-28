# KI-028: aviso "Class instances save to pr_other" na classe de dados

- **Status:** resolvido
- **Aplica-se a:** Infinity 26; classes criadas por `Rule-Obj-Class`
- **Fase:** authoring
- **Observado em:** 2026-11

## Assinatura
Leitura da classe devolve o aviso "Class instances save to pr_other"; banner de warning na tela da classe.

## Causa
Sem `pyCreateDedicatedTable`, os registros iriam para a tabela compartilhada.

## Diagnóstico (nível A)
`get-rule` da classe: `pyCreateDedicatedTable`. Modelo: classe de dados existente da Core.

## Correção
- **A (sozinho):** `update-rule` na classe com `pyCreateDedicatedTable = true`; a tabela passa a ser dedicada (`pr_<classe>`), provisionada no Configure source.

## Prevenção
O passo 1 de `data-object-playbook.md` já cria a classe com o flag.

## Verificação
Leitura de volta com o flag `true` e a tabela dedicada confirmada depois do Configure source.
