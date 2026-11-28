#!/usr/bin/env bash
# Gera os adaptadores a partir de harness/. Nunca edite os destinos à mão.
# Uso: sync-harness.sh [--check]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
MODE="apply"; [ "${1:-}" = "--check" ] && MODE="check"
STAGE="$(mktemp -d)"; trap 'rm -rf "$STAGE"' EXIT
TARGETS=(".github/skills" ".claude/skills" ".agents/skills")
MANIFEST=".harness-managed"

# 1. Monta o estado desejado em STAGE
: > "$STAGE/managed.new"
for d in harness/skills/*/; do
  n="$(basename "$d")"
  for t in "${TARGETS[@]}"; do
    mkdir -p "$STAGE/$t"; cp -R "$d" "$STAGE/$t/$n"
    echo "$t/$n" >> "$STAGE/managed.new"
  done
done
mkdir -p "$STAGE/.specify/memory"
cp harness/constitution.md "$STAGE/.specify/memory/constitution.md"
echo ".specify/memory/constitution.md" >> "$STAGE/managed.new"
mkdir -p "$STAGE/.github"
cat > "$STAGE/.github/copilot-instructions.md" <<'EOF'
<!-- Gerado por scripts/sync-harness.sh. Não edite. -->
As instruções deste repositório estão em `AGENTS.md` (na raiz). Siga-as.
EOF
echo ".github/copilot-instructions.md" >> "$STAGE/managed.new"
sort -o "$STAGE/managed.new" "$STAGE/managed.new"

# 2. Compara ou aplica
rc=0
while read -r rel; do
  if [ -d "$STAGE/$rel" ]; then
    if ! diff -r "$STAGE/$rel" "$rel" >/dev/null 2>&1; then
      if [ "$MODE" = "check" ]; then echo "DRIFT: $rel"; rc=1
      else rm -rf "$rel"; mkdir -p "$(dirname "$rel")"; cp -R "$STAGE/$rel" "$rel"; echo "atualizado: $rel"; fi
    fi
  else
    if ! cmp -s "$STAGE/$rel" "$rel" 2>/dev/null; then
      if [ "$MODE" = "check" ]; then echo "DRIFT: $rel"; rc=1
      else mkdir -p "$(dirname "$rel")"; cp "$STAGE/$rel" "$rel"; echo "atualizado: $rel"; fi
    fi
  fi
done < "$STAGE/managed.new"

# 3. Remove itens que eram gerenciados e saíram do harness
if [ -f "$MANIFEST" ]; then
  while read -r rel; do
    [ -z "$rel" ] && continue
    if ! grep -qxF "$rel" "$STAGE/managed.new" && [ -e "$rel" ]; then
      if [ "$MODE" = "check" ]; then echo "OBSOLETO: $rel"; rc=1
      else rm -rf "$rel"; echo "removido: $rel"; fi
    fi
  done < "$MANIFEST"
fi
if [ "$MODE" = "apply" ]; then cp "$STAGE/managed.new" "$MANIFEST"; fi
if [ "$rc" -eq 0 ]; then echo "OK ($MODE)"; else echo "Adaptadores fora de sincronia. Rode ./scripts/sync-harness.sh"; fi
exit "$rc"
