#!/usr/bin/env bash
# Hook GRAVADOR (somente observa; nunca nega nada, nunca escreve no stdout, sempre sai 0).
# Objetivo: descobrir o formato real do stdin de cada evento e quais ferramentas o cliente intercepta,
# antes de escrever hooks que neguem chamadas. Uso: record-event.sh <evento>
# Saida: harness/local/hook-recorder.local.jsonl (local, ignorado pelo Git). Remover quando a coleta acabar.
EVENT="${1:-desconhecido}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd)" || exit 0
OUT="$ROOT/harness/local/hook-recorder.local.jsonl"
mkdir -p "$ROOT/harness/local" 2>/dev/null || exit 0
PAYLOAD="$(cat 2>/dev/null | tr '\n\r' '  ' | cut -c1-3000)"
TS="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null)"
# JSON de uma linha; o payload vai como texto escapado (aspas e barras).
ESC="$(printf '%s' "$PAYLOAD" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')"
printf '{"ts":"%s","event":"%s","payload":"%s"}\n' "$TS" "$EVENT" "$ESC" >> "$OUT" 2>/dev/null
exit 0
