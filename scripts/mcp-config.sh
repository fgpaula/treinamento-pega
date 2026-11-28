#!/usr/bin/env bash
# Gera a configuracao de rede do MCP Pega para cada cliente (macOS e Linux).
# Aplica o que ficou registrado em KI-001 e KI-004, a partir de harness/local/env.local.yaml.
#
# Uso:  ./scripts/mcp-config.sh plan  <claude|codex|copilot|all>        (somente leitura; mostra o que mudaria)
#       ./scripts/mcp-config.sh apply <claude|codex|copilot|all> --yes  (so depois do "sim" da pessoa)
#
# Regras:
#  - plan nunca altera nada. apply sem --yes se comporta como plan.
#  - So configura rede (JAVA_TOOL_OPTIONS) quando network.https_proxy esta preenchido (KI-011: sem proxy nao se configura nada).
#  - Nunca imprime o host nem a URL do ambiente; usa <base_url>.
#  - Nunca remove nem sobrescreve configuracao existente sem backup; um alias existente com valor diferente e apenas reportado.
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${HARNESS_ENV_FILE:-$ROOT/harness/local/env.local.yaml}"
MODE="${1:-}"; TARGET="${2:-}"; YES=0
[ "${3:-}" = "--yes" ] && YES=1
ALIAS_NAME="pega-infinity-authoring-local"

ok()   { printf '[ok]       %s\n' "$1"; }
warn() { printf '[aviso]    %s\n' "$1"; }
todo() { printf '[mudaria]  %s\n' "$1"; }
done_() { printf '[aplicado] %s\n' "$1"; }
info() { printf '           %s\n' "$1"; }

usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
case "$MODE" in plan|apply) ;; *) usage ;; esac
case "$TARGET" in claude|codex|copilot|all) ;; *) usage ;; esac
[ "$MODE" = "apply" ] && [ "$YES" != "1" ] && { warn "apply sem --yes: mostrando apenas o plano (nada sera alterado)."; MODE="plan"; }

yget() {
  [ -f "$ENV_FILE" ] || return 0
  grep -E "^[[:space:]]*$1:" "$ENV_FILE" | head -1 \
    | sed -E "s/^[[:space:]]*$1:[[:space:]]*//; s/[[:space:]]+#.*$//; s/^\"//; s/\"[[:space:]]*$//; s/^'//; s/'[[:space:]]*$//"
}

[ -f "$ENV_FILE" ] || { warn "harness/local/env.local.yaml nao existe: copie harness/local/env.example.yaml e preencha."; exit 1; }
HOST="$(yget host)"; PROXY="$(yget https_proxy)"; BASE_URL="$(yget base_url)"
[ -z "$BASE_URL" ] && [ -n "$HOST" ] && BASE_URL="https://$HOST"

# Valor de JAVA_TOOL_OPTIONS: so quando ha proxy.
JOPTS=""
if [ -n "$PROXY" ]; then
  PH="${PROXY%:*}"; PP="${PROXY##*:}"
  JOPTS="-Dhttps.proxyHost=$PH -Dhttps.proxyPort=$PP"
  case "$(uname -s)" in
    Darwin) JOPTS="$JOPTS -Djavax.net.ssl.trustStoreType=KeychainStore -Djavax.net.ssl.trustStore=NONE" ;;
    *)      warn "fora do macOS o truststore do sistema nao e configurado por este script (importe a CA corporativa no Java, se houver inspecao TLS)." ;;
  esac
  ok "network.https_proxy definido: JAVA_TOOL_OPTIONS sera configurado"
else
  ok "network.https_proxy vazio: nenhuma opcao de rede sera configurada (KI-011)"
fi

STATUS=0

# ---- Claude Code: ~/.claude/settings.json, chave env.JAVA_TOOL_OPTIONS ----
do_claude() {
  echo "Claude Code (~/.claude/settings.json, env.JAVA_TOOL_OPTIONS)"
  command -v jq >/dev/null 2>&1 || { warn "jq ausente: nao e possivel editar o settings.json com seguranca (KI-019)."; STATUS=1; return; }
  local f="${CLAUDE_SETTINGS:-$HOME/.claude/settings.json}" cur=""
  [ -f "$f" ] && cur="$(jq -r '.env.JAVA_TOOL_OPTIONS // empty' "$f" 2>/dev/null)"
  if [ -z "$JOPTS" ]; then
    [ -n "$cur" ] && warn "ja existe JAVA_TOOL_OPTIONS no settings.json, mas o proxy esta vazio: confira se ainda e necessario (VPN, KI-011). Nada foi alterado." || ok "nada a configurar"
    return
  fi
  if [ "$cur" = "$JOPTS" ]; then ok "ja configurado com o valor esperado"; return; fi
  [ -n "$cur" ] && info "valor atual: $cur"
  info "valor novo:  $JOPTS"
  if [ "$MODE" = "plan" ]; then todo "gravaria env.JAVA_TOOL_OPTIONS (com backup do arquivo); reinicie o Claude Code por completo depois"; return; fi
  mkdir -p "$(dirname "$f")"
  [ -f "$f" ] && cp "$f" "$f.bak-$(date +%Y%m%d%H%M%S)" || echo '{}' > "$f"
  local tmp; tmp="$(mktemp)"
  if jq --arg v "$JOPTS" '.env = ((.env // {}) + {JAVA_TOOL_OPTIONS: $v})' "$f" > "$tmp"; then mv "$tmp" "$f"; done_ "settings.json atualizado (backup ao lado). Reinicie o Claude Code por completo."; else rm -f "$tmp"; warn "falha ao editar o settings.json; nada foi alterado."; STATUS=1; fi
}

# ---- Codex: alias local que reutiliza o start-server.sh do plugin ----
do_codex() {
  echo "Codex (alias $ALIAS_NAME)"
  command -v codex >/dev/null 2>&1 || { warn "codex nao encontrado: pule se voce nao usa o Codex."; return; }
  [ -n "$BASE_URL" ] || { warn "environment.host (ou base_url) vazio em env.local.yaml: necessario para o alias."; STATUS=1; return; }
  local start; start="$(find "${CODEX_HOME:-$HOME/.codex}" -path '*codex-runtime/bin/start-server.sh' 2>/dev/null | head -1)"
  [ -n "$start" ] || { warn "start-server.sh do plugin nao encontrado em ~/.codex: instale o plugin Pega Infinity Authoring no Codex primeiro."; STATUS=1; return; }
  if codex mcp list 2>/dev/null | grep -q "$ALIAS_NAME"; then
    ok "alias $ALIAS_NAME ja existe. Para alterar, remova-o e rode de novo (este script nao sobrescreve)."; return
  fi
  info "comando: codex mcp add $ALIAS_NAME --env PEGA_BASE_URL=<base_url>${JOPTS:+ --env JAVA_TOOL_OPTIONS=<valor>} -- bash <start-server.sh do plugin>"
  if [ "$MODE" = "plan" ]; then todo "criaria o alias; use o servidor $ALIAS_NAME em sessao nova do Codex"; return; fi
  if [ -n "$JOPTS" ]; then
    codex mcp add "$ALIAS_NAME" --env "PEGA_BASE_URL=$BASE_URL" --env "JAVA_TOOL_OPTIONS=$JOPTS" -- bash "$start" >/dev/null 2>&1
  else
    codex mcp add "$ALIAS_NAME" --env "PEGA_BASE_URL=$BASE_URL" -- bash "$start" >/dev/null 2>&1
  fi
  if [ $? -eq 0 ]; then done_ "alias criado. Abra uma sessao nova do Codex e use o servidor $ALIAS_NAME."; else warn "falha ao criar o alias."; STATUS=1; fi
}

# ---- Copilot: so orientacao (sintaxe do alias ainda a confirmar) ----
do_copilot() {
  echo "Copilot (VS Code)"
  if [ -z "$JOPTS" ]; then ok "nada a configurar (sem proxy)"; return; fi
  warn "a configuracao automatica de PROXY no Copilot ainda nao foi validada; nada sera alterado."
  info "caminho conhecido (fragil): env.JAVA_TOOL_OPTIONS no .mcp.json do plugin instalado em ~/.copilot/installed-plugins (uma atualizacao do plugin sobrescreve)."
  info "valor: $JOPTS"
  info "preferivel (a validar): alias local via copilot mcp add --env, como no Codex. Ver KI-004."
  info "plugin publico infinity-authoring 0.2.2: o host fica em ~/.infinity-rules-mcp/config.json (validado em teste); reinicie o cliente depois de mudar. Ver KI-035."
}

case "$TARGET" in
  claude)  do_claude ;;
  codex)   do_codex ;;
  copilot) do_copilot ;;
  all)     do_claude; echo; do_codex; echo; do_copilot ;;
esac
exit $STATUS
