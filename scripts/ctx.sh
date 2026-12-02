#!/usr/bin/env bash
# Contexto compacto da feature (contexto.md). Grava por secao, sem patch livre.
# Uso:
#   ctx.sh init   <pasta-da-feature>
#   ctx.sh append <pasta-da-feature> "<Secao>" "<texto de uma linha>"
#   ctx.sh replace <pasta-da-feature> "<Secao>" "<texto de uma linha>"   (substitui o conteudo da secao)
#   ctx.sh show   <pasta-da-feature>
#   ctx.sh check  <pasta-da-feature>      (avisa se passar de 40 linhas ou se houver URL/host)
#   ctx.sh checklist <pasta-da-feature>   (conta itens marcados e total em checklists/*.md)
# Nunca registra aprovacao de portao: quem aprova e uma pessoa, em status.md.
set -u
cmd="${1:-}"; dir="${2:-}"
[ -n "$cmd" ] && [ -n "$dir" ] || { sed -n '2,10p' "$0"; exit 2; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
f="$dir/contexto.md"
case "$cmd" in
  init)
    [ -f "$f" ] && { echo "[ok] ja existe: $f"; exit 0; }
    mkdir -p "$dir" && cp "$ROOT/specs/_template/contexto.md" "$f" && echo "[ok] criado: $f" ;;
  append|replace)
    sec="${3:-}"; txt="${4:-}"
    [ -f "$f" ] || { echo "[falha] $f nao existe; rode init"; exit 1; }
    [ -n "$sec" ] && [ -n "$txt" ] || { echo "[falha] informe secao e texto"; exit 2; }
    grep -qx "## $sec" "$f" || { echo "[falha] secao inexistente: $sec"; exit 1; }
    tmp="$(mktemp)"
    awk -v sec="## $sec" -v txt="- $txt" -v mode="$cmd" '
      function flush() { if (insec && !done) { print txt; done=1 } }
      $0==sec { print; insec=1; if (mode=="replace") skip=1; next }
      /^## / { if (insec) { flush(); insec=0; skip=0 } }
      { if (insec && skip && $0 ~ /^- /) next; print }
      END { if (insec) flush() }
    ' "$f" > "$tmp" && mv "$tmp" "$f" && echo "[ok] $cmd em '$sec'" ;;
  show) cat "$f" ;;
  check)
    n="$(wc -l < "$f" | tr -d ' ')"; rc=0
    [ "$n" -le 40 ] || { echo "[aviso] $n linhas (max 40): resuma"; rc=1; }
    grep -niE 'https?://|\.pegademo|\.pegacloud' "$f" && { echo "[aviso] URL ou host no contexto"; rc=1; }
    [ $rc -eq 0 ] && echo "[ok] contexto dentro do limite ($n linhas)"; exit $rc ;;
  checklist)
    tot=0; ok=0
    for c in "$dir"/checklists/*.md; do [ -f "$c" ] || continue
      t=$(grep -cE '^- \[( |x|X)\]' "$c"); k=$(grep -cE '^- \[(x|X)\]' "$c")
      echo "$(basename "$c"): $k/$t"; tot=$((tot+t)); ok=$((ok+k)); done
    echo "total: $ok/$tot" ;;
  *) echo "[falha] comando desconhecido: $cmd"; exit 2 ;;
esac
