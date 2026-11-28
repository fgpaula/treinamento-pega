# KI-002: login OAuth expira (timeout) ou o ambiente não responde

- **Status:** resolvido
- **Aplica-se a:** todos os clientes
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
- Erro de timeout aguardando o callback do login
- O navegador não abre, ou abre e a página não carrega
- O ambiente estava parado ou "hibernando" (ambientes de demonstração dormem por inatividade)

## Causa
O servidor MCP espera o callback em `http://localhost:8888/callback` por **120 segundos**. Se o ambiente está acordando ou a pessoa não conclui o login a tempo, a espera expira.

## Diagnóstico (nível A, somente leitura)
1. Abrir o endereço do ambiente no navegador: demora ou erro indica ambiente dormindo.
2. Porta do callback ocupada: `lsof -i :8888` (outro processo usando a porta impede o retorno).
3. Distinguir de KI-001: aqui o erro é de **espera** (timeout), não de **troca** do código.

## Correção
- **A (sozinho):** avisar a pessoa antes da primeira chamada ("o navegador vai abrir; conclua em até 2 minutos") e repetir a chamada uma vez.
- **B (com o sim da pessoa):** se a porta 8888 estiver ocupada, encerrar o processo que a usa, mostrando qual é antes.
- **C (só humano):** acordar o ambiente pelo portal de demonstração, se for o caso.

## Prevenção
O preflight acorda o ambiente (abrir a URL no navegador) e avisa o tempo limite antes do login.

## Verificação
A chamada seguinte conclui o login e devolve dados.
