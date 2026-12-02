#!/usr/bin/env bash
# Hook preToolUse do harness (camada 4: reforco, nunca a unica barreira).
# Le o evento JSON do stdin. Modo: HARNESS_HOOK_MODE=warn (padrao: registra e avisa) | deny (nega com motivo).
# Regras:
#  G1  escrita no Pega (create-rule, update-rule, copy-rule, create-case, perform-action) exige em specs/*/status.md:
#      portao 3 (Tasks + Analyze) aprovado por pessoa (linha "Portão 3", coluna Quem; formato antigo: "4. Plano de authoring") e "Decisao de branch" != pendente.
#      v0.3.2: tambem exige a Data do portao 3 e a linha "Dados necessarios no ambiente" != pendente.
#  G2  4a leitura de skill seguida, sem chamada de ferramenta do Pega entre elas.
#  G3  4a chamada search/list-rules em sequencia sem outra ferramenta Pega diferente no meio (orcamento de leituras).
# Falha segura: qualquer erro interno => sai 0 sem negar (timeout do cliente tambem nao nega).
MODE="${HARNESS_HOOK_MODE:-warn}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd)" || exit 0
STATE="$ROOT/harness/local/hook-state.local"
LOG="$ROOT/harness/local/hook-gate.local.log"
mkdir -p "$ROOT/harness/local" 2>/dev/null || exit 0
IN="$(cat 2>/dev/null)"
TOOL="$(printf '%s' "$IN" | sed -n 's/.*"toolName":"\([^"]*\)".*/\1/p' | head -1)"
SID="$(printf '%s' "$IN" | sed -n 's/.*"sessionId":"\([^"]*\)".*/\1/p' | head -1)"
[ -n "$TOOL" ] || exit 0
SHORT="${TOOL#pega-infinity-authoring-}"

verdict() { # $1 = regra, $2 = motivo
  printf '%s %s %s %s\n' "$(date -u +%FT%TZ)" "$MODE" "$1" "$SHORT" >> "$LOG" 2>/dev/null
  if [ "$MODE" = "deny" ]; then
    printf '{"permissionDecision":"deny","permissionDecisionReason":"[harness %s] %s"}\n' "$1" "$2"
  fi
  exit 0
}

# estado por sessao: contadores simples em arquivo (reinicia quando muda a sessao)
[ "$(sed -n '1p' "$STATE" 2>/dev/null)" = "$SID" ] || printf '%s\n0\n0\n\n' "$SID" > "$STATE" 2>/dev/null
SK="$(sed -n '2p' "$STATE" 2>/dev/null)"; RD="$(sed -n '3p' "$STATE" 2>/dev/null)"; LAST="$(sed -n '4p' "$STATE" 2>/dev/null)"
SK="${SK:-0}"; RD="${RD:-0}"
save() { printf '%s\n%s\n%s\n%s\n' "$SID" "$SK" "$RD" "$LAST" > "$STATE" 2>/dev/null; }

# Teste seguro do G1: HARNESS_HOOK_TEST_WRITE_TOOL=<ferramenta de leitura> faz o hook tratar essa ferramenta como escrita.
KEY="$SHORT"; [ -n "${HARNESS_HOOK_TEST_WRITE_TOOL:-}" ] && [ "$SHORT" = "$HARNESS_HOOK_TEST_WRITE_TOOL" ] && KEY="create-rule"
case "$KEY" in
  create-rule|update-rule|copy-rule|create-case|perform-action)
    SF="$(ls -t "$ROOT"/specs/*/status.md 2>/dev/null | grep -v _template | head -1)"
    if [ -z "$SF" ]; then verdict G1 "escrita no Pega sem specs/<id>/status.md. Conclua spec, clarify e plano aprovado antes de escrever."; fi
    if grep -E '^\|[[:space:]]*Portão [123]' "$SF" >/dev/null 2>&1; then
      # formato novo: portao 3 (Tasks + Analyze) com Quem preenchido por uma pessoa (nao agente)
      P3="$(grep -E '^\|[[:space:]]*Portão 3' "$SF" | head -1 | awk -F'|' '{gsub(/^[ \t]+|[ \t]+$/,"",$3); print $3}')"
      if [ -z "$P3" ]; then
        verdict G1 "portao 3 (Tasks + Analyze) sem aprovacao registrada em status.md. Passe pelos portoes 1, 2 e 3 antes de escrever no Pega."
      fi
      D3="$(grep -E '^\|[[:space:]]*Portão 3' "$SF" | head -1 | awk -F'|' '{gsub(/^[ \t]+|[ \t]+$/,"",$4); print $4}')"
      if [ -z "$D3" ]; then
        verdict G1 "portao 3 sem data em status.md (coluna Data). Registre nome e data da pessoa antes de escrever no Pega."
      fi
      if printf '%s' "$P3" | grep -Eiq 'claude|copilot|agente|agent|gpt|assistant|modelo|(^|[^[:alpha:]])auto([^[:alpha:]]|$)|^ia$'; then
        verdict G1 "portao 3 registrado com nome de agente ($P3). A aprovacao tem de ser de uma pessoa."
      fi
    elif ! grep -E '^\|[[:space:]]*4\. Plano de authoring[[:space:]]*\|[[:space:]]*[^|[:space:]]' "$SF" >/dev/null 2>&1; then
      verdict G1 "plano de authoring sem aprovacao registrada em status.md (linha 4. Plano de authoring, coluna Quem). Nao escreva no Pega."
    fi
    if grep -E 'Decisão de branch[^|]*\|[[:space:]]*pendente' "$SF" >/dev/null 2>&1; then
      verdict G1 "decisao de branch (nova ou reutilizar) pendente em status.md. Nao escreva no Pega."
    fi
    if grep -E 'Dados necess.{1,2}rios no ambiente[^|]*\|[[:space:]]*pendente' "$SF" >/dev/null 2>&1; then
      verdict G1 "dados necessarios no ambiente pendentes em status.md (nao se aplica, ok ou manual). Nao escreva no Pega."
    fi
    SK=0; RD=0; LAST="$SHORT"; save ;;
  skill)
    SK=$((SK+1)); LAST="skill"; save
    [ "$SK" -gt 3 ] && verdict G2 "$SK leituras de skill seguidas sem chamar ferramenta. Chame a ferramenta do Pega ou responda a pessoa."
    ;;
  search|list-rules)
    SK=0
    if [ "$LAST" = "search" ] || [ "$LAST" = "list-rules" ]; then RD=$((RD+1)); else RD=1; fi
    LAST="$SHORT"; save
    [ "$RD" -gt 6 ] && verdict G3 "$RD buscas seguidas (search/list-rules). Orcamento esgotado: registre 'nao verificado' ou pergunte a pessoa."
    ;;
  *) SK=0; case "$SHORT" in get-rule|get-application|list-application-objects|list-available-applications) RD=0;; esac; LAST="$SHORT"; save ;;
esac
exit 0
