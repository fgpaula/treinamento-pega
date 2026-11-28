# KI-012: arquivo de sessão OAuth do MCP aparece no repositório

- **Status:** resolvido
- **Aplica-se a:** todos os clientes
- **Fase:** qualquer (commit e push)
- **Observado em:** 2026-11

## Assinatura
`.infinity-rules-mcp/oauth-session.json` em `git status` ou em `git ls-files`. Grep por `oauth-session` retorna o arquivo dentro do repositório.

## Causa
O servidor MCP grava a sessão OAuth (que pode conter tokens) em `.infinity-rules-mcp/`, no diretório de trabalho em que foi iniciado, que é a raiz do repositório. Um `git add -A` sem conferir o `git status` a leva para o commit.

## Diagnóstico (nível A, somente leitura)
- Versionado? `git ls-files .infinity-rules-mcp`
- Ignorado? `git check-ignore -v .infinity-rules-mcp/oauth-session.json`
- Já publicado? Comparar `git log origin/main` com os commits que contêm o arquivo: `git log --format='%h %s' -- .infinity-rules-mcp/oauth-session.json`
- Não abrir o conteúdo do arquivo.

## Correção
- **A (sozinho):** garantir `.infinity-rules-mcp/` no `.gitignore`.
- **B (com o sim da pessoa), se já foi versionado e ainda NÃO publicado:** remover do histórico local (`git filter-branch --index-filter 'git rm -r --cached --ignore-unmatch -q .infinity-rules-mcp' <base>..HEAD`, com alterações guardadas antes), apagar o backup `refs/original/…` e conferir que `git log -- <arquivo>` não retorna nada. Publicar só o `main`, nunca `--all` nem `--mirror`.
- **C (só humano), se já foi publicado:** tratar a sessão como exposta. Encerrar a sessão/revogar tokens pelo Pega e pedir limpeza do histórico remoto à pessoa responsável pelo repositório.

## Prevenção
`.gitignore` cobre `.infinity-rules-mcp/`, `logs/` e `harness/local/*.local.*`. Antes de qualquer commit: `git add -A && git status --short`, conferindo a lista. Os checkpoints `refs/agents/…` e `refs/codex/…` são locais das ferramentas e não são enviados por `git push origin main`.

## Verificação
`git ls-files .infinity-rules-mcp` não retorna nada e `git log -- .infinity-rules-mcp/oauth-session.json` também não.
