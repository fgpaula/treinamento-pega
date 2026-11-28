# KI-019: dependência de execução do Spec Kit ausente (jq, bash, utilitários, identidade Git, arquivos)

- **Status:** hipótese (dependências extraídas dos scripts do Spec Kit 1.0.13; falha não reproduzida aqui)
- **Aplica-se a:** macOS e Linux (os scripts são bash)
- **Fase:** spec
- **Observado em:** 2026-11

## Assinatura
Um comando `speckit-*` falha ou termina sem criar `specs/`; `jq: command not found`; `python3: command not found`; erro de arquivo não encontrado em `.specify/…`; `git commit` recusa por falta de identidade.

## Causa
Os scripts de `.specify/scripts/bash` dependem de `bash`, `jq` (muito usado), `python3` e dos utilitários `sed`, `grep`, `awk`, `tr`, `find`, `mktemp`, `date`. O fluxo também exige os arquivos do Spec Kit (scripts, templates, fluxo e estado da integração), um repositório Git válido e, para commitar, `user.name` e `user.email`. Versão do CLI diferente da registrada em `.specify/integration.json` pode gerar comportamento inesperado.

## Diagnóstico (nível A, somente leitura)
`./scripts/preflight-tools.sh` (itens `bash`, `jq`, `utilitarios-posix`, `git-repo`, `git-identidade`, `speckit-arquivos`, `speckit-versao`).

## Correção
- **A (sozinho):** listar exatamente o que falta.
- **B (com o sim da pessoa):** orientar a instalação do `jq` (por exemplo `brew install jq`, pelo canal aprovado) e `git config --global user.name` / `user.email`. Arquivo faltando no repositório: `git status` e `git checkout -- <arquivo>`, ou reaplicar a integração com o `specify`. Versão divergente: alinhar o CLI ao repositório antes de seguir.
- **C (só humano):** instalação que exige permissão de administrador.

## Prevenção
O preflight trata todas essas dependências como obrigatórias; o Spec Kit é obrigatório neste harness.

## Verificação
`./scripts/preflight-tools.sh` sem `[falha]` nesses itens.
