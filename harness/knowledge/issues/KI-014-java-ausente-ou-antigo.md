# KI-014: Java ausente ou abaixo de 17 (o servidor MCP não sobe)

- **Status:** hipótese para o sintoma (origem: Lab 0); a leitura da versão foi observada e testada
- **Aplica-se a:** todos os clientes (o Pega MCP roda em Java)
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
`java: command not found`; `java -version` mostra 1.8, 11 ou outra versão menor que 17; o servidor MCP não inicia (`[err] java is required on PATH` no script do plugin do Codex).

## Causa
O servidor Pega MCP é um JAR e exige Java 17 ou superior. Pode haver um Java antigo na frente no PATH.

## Detalhe observado
Com `JAVA_TOOL_OPTIONS` definido (caso de quem configurou o proxy, ver KI-001 e KI-004), o `java -version` imprime antes uma linha `Picked up JAVA_TOOL_OPTIONS: ...`. Ler a versão da primeira linha dá resultado errado; leia a linha que contém `version "`. O `preflight-tools.sh` já faz isso.

## Diagnóstico (nível A, somente leitura)
`./scripts/preflight-tools.sh` (item `java`). No macOS, `/usr/libexec/java_home -V` lista os JDKs instalados. Para escolher o instalador certo, `uname -m`: `arm64` é Apple Silicon e `x86_64` é Intel.

## Correção
- **A (sozinho):** reportar a versão encontrada e a arquitetura.
- **B (com o sim da pessoa):** orientar a instalação do JDK 17+ pelo canal aprovado; abrir um terminal novo; se houver mais de um JDK, apontar `JAVA_HOME` para o 17+.
- **C (só humano):** instalação que exige permissão de administrador.

## Verificação
`java -version` mostra 17 ou superior e o script reporta `[ok] java`.
