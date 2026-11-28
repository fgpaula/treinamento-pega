#!/usr/bin/env bash
# Regressao KI-033: falha se um chat exportado (JSON do Copilot) tiver leituras de skill demais
# e poucas chamadas de ferramenta Pega. Uso: check-skill-loop.sh <chat.json> [max-leituras=8]
set -u
F="${1:-}"; MAX="${2:-8}"
[ -f "$F" ] || { echo "uso: $0 <chat.json> [max]"; exit 2; }
READS=$(grep -oE 'SKILL\.md' "$F" | wc -l | tr -d ' ')
TOOLS=$(grep -oE '"(list-skills|list-available-applications|get-application|get-rule|list-rules)"' "$F" | wc -l | tr -d ' ')
echo "leituras de SKILL.md: $READS | chamadas Pega: $TOOLS | limite de leituras: $MAX"
if [ "$READS" -gt "$MAX" ] && [ "$TOOLS" -eq 0 ]; then echo "[falha] laco de leitura de skills sem chamada de ferramenta (KI-033)"; exit 1; fi
echo "[ok]"
