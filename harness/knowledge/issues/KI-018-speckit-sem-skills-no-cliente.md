# KI-018: o cliente não enxerga os comandos `speckit-*`

- **Status:** aberto (o Spec Kit está instalado só para o Copilot; falta para Claude Code e Codex)
- **Aplica-se a:** Claude Code e Codex (o Copilot tem)
- **Fase:** spec (bloqueia o fluxo)
- **Observado em:** 2026-11

## Assinatura
O preflight do Claude Code reportou "`.specify/` presente, mas nenhum `speckit-*` na lista de skills desta sessão". No `preflight-tools.sh`: `speckit-skills:.claude/skills` ou `speckit-skills:.agents/skills` com `MISSING`.

## Causa
O Spec Kit gera os comandos por assistente. Hoje só a integração do Copilot está instalada (`.github/skills/speckit-*`); as de Claude Code e Codex ainda não foram geradas.

## Diagnóstico (nível A, somente leitura)
`./scripts/preflight-tools.sh` (itens `speckit-skills:*`). Raiz errada também esconde as skills: ver KI-007.

## Correção
- **A (sozinho):** informar que o Spec Kit é **obrigatório** neste harness e que o fluxo não avança além do preflight neste cliente até a integração existir. Não improvisar spec, plano ou tarefas fora do Spec Kit.
- **B (com o sim da pessoa):** gerar a integração do cliente com o CLI `specify` (opções e diretórios conforme `specify --help` da versão em uso, hoje 1.0.13), versionar o resultado e rodar `./scripts/sync-harness.sh --check`. Não copiar à mão os arquivos do Copilot.
- **C (só humano):** decisão de atualizar a versão do Spec Kit.

## Prevenção
O preflight trata o Spec Kit como obrigatório por cliente. A instalação das integrações de Claude Code e Codex é item da Parte 2.

## Verificação
`speckit-skills:<cliente>` fica `OK` e os comandos `speckit-*` aparecem no cliente.
