#!/usr/bin/env bash
# Monta o repositorio PROPRIO da pessoa a partir de um clone COMPLETO do oficial (KI-034).
# Nao copia arquivos: reaproveita o clone (com .gitignore, .githooks, .specify, CLAUDE.md) e troca os remotes.
# Uso: ./scripts/new-student-repo.sh <url-do-seu-repositorio-vazio> [--yes]
#  - torna o oficial somente leitura (setup-readonly.sh: origin -> upstream, push desativado);
#  - adiciona o seu repositorio como origin;
#  - publica a branch atual no seu repositorio, so depois do "sim" (ou --yes).
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
URL="${1:-}"; YES="${2:-}"
[ -n "$URL" ] || { echo "uso: $0 <url-do-seu-repositorio-vazio> [--yes]"; exit 2; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "[falha] nao e um repositorio Git"; exit 1; }
for f in .gitignore .githooks/pre-push .specify/integration.json AGENTS.md harness/upstream.yaml; do
  [ -e "$f" ] || { echo "[falha] clone incompleto: falta $f. Clone o oficial de novo, nao copie arquivos."; exit 1; }
done
./scripts/setup-readonly.sh || exit 1
if git remote get-url origin >/dev/null 2>&1; then
  echo "[aviso] origin ja existe: $(git remote get-url origin | sed -E 's#://[^@/]*@#://#')"
else
  git remote add origin "$URL" && echo "[ok] origin = seu repositorio"
fi
BR="$(git branch --show-current)"
echo "Vou publicar a branch '$BR' no seu repositorio (origin). Nada vai para o oficial."
if [ "$YES" != "--yes" ]; then
  printf 'Confirma? (sim/nao): '; read -r A; [ "$A" = "sim" ] || { echo "Cancelado."; exit 0; }
fi
git push -u origin "$BR" && echo "[ok] publicado em origin/$BR"
git check-ignore -q harness/local/env.local.yaml && echo "[ok] harness/local/ ignorado pelo Git" || echo "[falha] harness/local/ nao esta ignorado"
