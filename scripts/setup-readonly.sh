#!/usr/bin/env bash
# Torna este clone somente leitura para o repositorio oficial do harness (constitution XIII).
# Idempotente. Nao faz commit, nao faz push e nao altera identidade de Git.
#  - se "origin" aponta para o oficial, renomeia para "upstream";
#  - desativa o push em "upstream";
#  - ativa o hook pre-push (core.hooksPath = .githooks).
# O mantenedor nao precisa rodar este script (ou usa HARNESS_MAINTAINER=1 ao dar push).
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1

OFFICIAL="$(grep -E '^official_repo:' harness/upstream.yaml 2>/dev/null | head -1 | sed -E 's/^official_repo:[[:space:]]*//; s/[[:space:]]+#.*$//; s/^"//; s/"$//')"
[ -n "$OFFICIAL" ] || { echo "[falha] official_repo ausente em harness/upstream.yaml"; exit 1; }

norm() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' \
    | sed -E 's#^git@github\.com:#https://github.com/#; s#^ssh://git@github\.com/#https://github.com/#; s#\.git/?$##; s#/$##'
}

if git remote get-url origin >/dev/null 2>&1; then
  if [ "$(norm "$(git remote get-url origin)")" = "$(norm "$OFFICIAL")" ]; then
    git remote rename origin upstream && echo "[ok] origin (oficial) renomeado para upstream"
  fi
fi

if git remote get-url upstream >/dev/null 2>&1; then
  git remote set-url --push upstream DISABLED_read_only_repository
  echo "[ok] push desativado em upstream"
else
  echo "[aviso] nenhum remote aponta para o repositorio oficial (nada a bloquear)"
fi

git config core.hooksPath .githooks && echo "[ok] hook pre-push ativo (.githooks)"

if git remote get-url origin >/dev/null 2>&1; then
  echo "[ok] origin: seu repositorio proprio (configurado)"
else
  echo "[pendente] adicione o seu repositorio: git remote add origin <url-do-seu-repositorio>"
  echo "           para receber atualizacoes do oficial: git pull upstream main"
fi
