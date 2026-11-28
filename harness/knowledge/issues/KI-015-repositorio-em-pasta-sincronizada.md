# KI-015: repositório dentro de pasta sincronizada (OneDrive, iCloud, Dropbox)

- **Status:** hipótese (origem: Lab 0; não reproduzido neste harness)
- **Aplica-se a:** todos os sistemas
- **Fase:** preflight
- **Observado em:** 2026-11 (relato do Lab 0)

## Assinatura
Erros estranhos do Git, arquivos "conflitados", `index.lock` recorrente, repositório que "muda sozinho". O caminho contém `OneDrive`, `CloudStorage`, `iCloud`, `Mobile Documents`, `Dropbox` ou `Google Drive`.

## Causa
O sincronizador reescreve ou bloqueia arquivos durante operações do Git e pode corromper o repositório.

## Diagnóstico (nível A, somente leitura)
`./scripts/preflight-tools.sh` (item `pasta-sincronizada`), que olha o caminho da raiz do repositório e não imprime o caminho.

## Correção
- **A (sozinho):** avisar antes de qualquer commit se estiver em pasta sincronizada.
- **B (com o sim da pessoa):** clonar de novo numa pasta local (por exemplo `~/Projetos`) e abrir o VS Code nessa raiz. Se houver trabalho não commitado, copiá-lo antes de apagar o clone antigo.
- **C (só humano):** apagar o clone antigo.

## Verificação
O item `pasta-sincronizada` fica `[ok]`.
