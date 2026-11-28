# KI-036: classe de dados sem data page (D_<Nome>) tratada como bloqueio

- **Status:** resolvido (a validar no próximo teste)
- **Aplica-se a:** Infinity 26, Pega MCP, Copilot
- **Fase:** discovery | plano
- **Observado em:** 2026-11
- **Fonte oficial:** documentação oficial, https://docs.pega.com/data-management-and-integration/87/basic-concepts-data-modeling: data objects são contêineres de campos, data pages e views; a data page contém os campos definidos pelo data object e a fonte pertence à data page. A página não afirma de forma explícita que um data object existe sem fonte; a evidência direta é a observação neste ambiente (KI-026, Pais/Estado, e as quatro classes da US-65).

## Assinatura
"as classes existem, mas não estão registradas como Data Objects e não há D_<classe>"; plano bloqueado; pergunta à pessoa "como seguir?".

## Causa
O agente tratou a ausência de data page como lacuna a resolver na própria US. É o degrau 1 de 3 do ciclo de um data object (modelo, registrado, fonte configurada), e cada degrau pode ter história própria no backlog do Blueprint.

## Diagnóstico (nível A, somente leitura)
`list-application-objects` (registrado?), `get-rule` da classe e das propriedades (modelo), `search`/`list-rules` por `D_<Nome>` (fonte). Procurar história irmã no Workbench pelo nome do objeto.

## Correção
- **A (sozinho):** classificar o degrau na spec; reportar a história irmã ou "não encontrada (lista incompleta)".
- **B (com o sim da pessoa):** planejar a referência como dependência de outra história.
- **C (só humano):** registro e Configure source pelo Data Designer.

## Prevenção
`pega-discovery` passos 10 e 11; `AGENTS.md` "Consulte antes de perguntar".

## Verificação
A spec traz o degrau de cada objeto e o plano não bloqueia por ausência de `D_<Nome>`.
