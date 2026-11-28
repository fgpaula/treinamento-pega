# KI-026: classe de dados criada por regra não aparece em Data Objects (ou "o agente não cria data objects")

- **Status:** resolvido
- **Aplica-se a:** Infinity 26, App Studio, Pega MCP
- **Fase:** authoring
- **Observado em:** 2026-11

## Assinatura
Painel Data Objects vazio (`dataObjects[0]`) apesar de a classe existir; skill `methodology-case-data-modeling`: "Creating Data Objects is not supported through the agent".

## Causa
Falta o **registro** como data object (uma regra que o `create-rule` não lista) e, depois dele, a **fonte** (Configure source). A classe, as propriedades, a chave e a class metadata o agente cria por regra; a frase da skill se refere ao registro, não à criação da classe.

## Diagnóstico (nível A)
`get-rule` da classe e da `Rule-ClassMetadata`; no App Studio, o botão **+** do painel Data Objects lista a classe em Data Types.

## Correção
- **A (sozinho):** criar classe, propriedades e class metadata por regra e ler de volta.
- **C (só humano):** Data Designer, **+**, Data Types (*View all* se preciso), marcar só a classe (não a `History-...`), OK; depois **Configure source** com *Local data storage*.

## Prevenção
`harness/context/data-object-playbook.md` e `mcp-authoring-limits.md`; o plano já marca a adoção como passo manual curto.

## Verificação
O data object aparece em Data Objects; D_<Nome> e D_<Nome>List existem na branch.
