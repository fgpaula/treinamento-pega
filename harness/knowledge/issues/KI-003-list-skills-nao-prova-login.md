# KI-003: `list-skills` responde, mas não prova que há login

- **Status:** resolvido
- **Aplica-se a:** Pega MCP, todos os clientes
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
`list-skills` e `get-skill` funcionam, enquanto `list-available-applications` ou outras chamadas ao ambiente falham.

## Causa
As skills de runtime vêm empacotadas com o servidor MCP e não exigem autenticação nem o ambiente. Um catálogo de skills respondendo não significa token válido.

## Diagnóstico (nível A)
Chamar `list-available-applications` (leitura). Só uma resposta com aplicações prova login e conexão com o ambiente.

## Correção
- **A (sozinho):** nunca declarar "MCP pronto" com base em `list-skills`. Use `list-available-applications` e `get-application`.

## Prevenção
O preflight marca "login verificado" somente após uma chamada autenticada bem-sucedida.

## Verificação
`list-available-applications` devolve a aplicação atual.
