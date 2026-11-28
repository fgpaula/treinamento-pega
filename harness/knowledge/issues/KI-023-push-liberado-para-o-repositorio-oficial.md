# KI-023: clone com push liberado para o repositório oficial do harness

- **Status:** resolvido
- **Aplica-se a:** todos os sistemas; qualquer pessoa que clonou o repositório oficial
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
O preflight mostra `repo-somente-leitura` como pendente ("permite push para o repositório oficial") ou `hook-pre-push` inativo. Ou: `git remote -v` mostra o repositório oficial com push em `origin`.

## Causa
O repositório oficial é somente leitura para quem o usa (constitution XIII). Quem clona recebe `origin` apontando para ele; sem ajuste, um `git push` tentaria escrever lá (o GitHub recusa sem permissão, mas a recusa só vem depois de a pessoa tentar).

## Diagnóstico (nível A, somente leitura)
- `./scripts/preflight-tools.sh` (Windows: `.\scripts\preflight-tools.ps1`): itens `repo-somente-leitura` e `hook-pre-push`.
- `git remote -v` e `git config core.hooksPath`.

## Correção
- **A (sozinho, configuração local do clone):** rodar `./scripts/setup-readonly.sh` (Windows: `.\scripts\setup-readonly.ps1`). Ele renomeia `origin` para `upstream`, desativa o push em `upstream` e ativa o hook pre-push. Não faz commit nem push.
- **B (com o "sim" da pessoa):** adicionar o repositório próprio da pessoa: `git remote add origin <url>`. Atualizações do oficial: `git pull upstream main`.
- **C (só humano):** criar o repositório próprio no GitHub e autenticar (`gh auth login`).
- **Mantenedor:** usa `HARNESS_MAINTAINER=1` para dar push e para o preflight não acusar pendência.

## Prevenção
Camadas (constitution XIII): permissões do GitHub, push desativado no clone, hook pre-push e verificação no preflight. Instrução ao agente sozinha não basta.

## Verificação
O preflight mostra `[ok] repo-somente-leitura` e `[ok] hook-pre-push`; `git push upstream main` falha com `DISABLED_read_only_repository`.
