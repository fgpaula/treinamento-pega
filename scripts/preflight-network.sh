#!/usr/bin/env bash
# Checagem de rede do preflight (somente leitura). macOS e Linux.
# Lê harness/local/env.local.yaml (environment.host, network.https_proxy).
# Não imprime o host nem a URL do ambiente; usa o rótulo <host>.
# Códigos de saída: 0 = ok ou nada a checar, 1 = problema encontrado.
# Mapeia cada achado para a base de problemas: harness/knowledge/INDEX.md

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${HARNESS_ENV_FILE:-$ROOT/harness/local/env.local.yaml}"
TIMEOUT="${PREFLIGHT_TIMEOUT:-20}"
PROBLEMS=0

ok()   { printf '[ok]    %s\n' "$1"; }
warn() { printf '[aviso] %s\n' "$1"; }
fail() { printf '[falha] %s\n' "$1"; PROBLEMS=$((PROBLEMS + 1)); }
info() { printf '        %s\n' "$1"; }

# Lê um valor simples de "chave: valor" do YAML (remove aspas e comentário).
yget() {
  [ -f "$ENV_FILE" ] || return 0
  grep -E "^[[:space:]]*$1:" "$ENV_FILE" | head -1 \
    | sed -E "s/^[[:space:]]*$1:[[:space:]]*//; s/[[:space:]]+#.*$//; s/^\"//; s/\"[[:space:]]*$//; s/^'//; s/'[[:space:]]*$//"
}

HOST="$(yget host)"
PROXY="$(yget https_proxy)"

echo "Preflight de rede (somente leitura)"

# 0. Fontes oficiais de consulta (independe do ambiente da pessoa).
# Só prova alcance HTTP. Não prova que o conteúdo foi lido: páginas renderizadas por
# JavaScript podem exigir navegador. Se o agente não conseguir ler, deve dizer que não verificou.
for D in docs.pega.com support.pega.com community.pega.com forums.pega.com academy.pega.com; do
  C="$(curl -s -o /dev/null -w '%{http_code}' --max-time "$TIMEOUT" "https://$D/" 2>/dev/null)"
  [ -z "$C" ] && C="000"
  case "$C" in
    2*|3*) ok "fonte oficial $D: HTTP $C (alcance; conteúdo não verificado por esta checagem)" ;;
    000)   warn "fonte oficial $D: sem resposta. Consulta não verificada." ;;
    *)     warn "fonte oficial $D: HTTP $C. Consulta não verificada." ;;
  esac
done
info "Se uma página não trouxer o texto por curl (JavaScript), usar o navegador ou dizer que não foi verificado."

if [ ! -f "$ENV_FILE" ]; then
  warn "harness/local/env.local.yaml não existe: copie harness/local/env.example.yaml e preencha. Checagem de rede pulada."
  exit 0
fi
if [ -z "$HOST" ]; then
  warn "environment.host vazio em env.local.yaml: checagem de alcance pulada (o host é opcional)."
  exit 0
fi
command -v curl >/dev/null 2>&1 || { warn "curl não encontrado: checagem de alcance pulada."; exit 0; }

# 1. Proxy do sistema (macOS): só indica se há PAC ou proxy; não imprime a URL do PAC.
if command -v scutil >/dev/null 2>&1; then
  SYS="$(scutil --proxy 2>/dev/null)"
  if printf '%s' "$SYS" | grep -q 'ProxyAutoConfigEnable : 1'; then
    ok "o sistema usa PAC (navegador passa pelo proxy; CLIs e Java não)"
  elif printf '%s' "$SYS" | grep -q 'HTTPSEnable : 1'; then
    ok "o sistema usa proxy HTTPS fixo"
  else
    ok "o sistema não configura proxy"
  fi
fi

# 2. Alcance direto
DIRECT="$(curl -s -o /dev/null -w '%{http_code}' --max-time "$TIMEOUT" "https://$HOST/" 2>/dev/null)"
[ -z "$DIRECT" ] && DIRECT="000"
case "$DIRECT" in
  2*|3*) ok "alcance direto a <host>: HTTP $DIRECT" ; NEED_PROXY=0 ;;
  403)   warn "alcance direto a <host>: HTTP 403 (típico de balanceador que só aceita o proxy corporativo)"; NEED_PROXY=1 ;;
  000)   fail "sem resposta de <host> em ${TIMEOUT}s (ambiente hibernando, VPN ou nome incorreto). Ver KI-002."; NEED_PROXY=0 ;;
  *)     warn "alcance direto a <host>: HTTP $DIRECT"; NEED_PROXY=0 ;;
esac

# 3. Alcance pelo proxy
VIA_PROXY=""
if [ -n "$PROXY" ]; then
  VIA_PROXY="$(curl -s -o /dev/null -w '%{http_code}' --max-time "$TIMEOUT" -x "http://$PROXY" "https://$HOST/" 2>/dev/null)"
  [ -z "$VIA_PROXY" ] && VIA_PROXY="000"
  case "$VIA_PROXY" in
    2*|3*) ok "alcance pelo proxy configurado: HTTP $VIA_PROXY"; [ "$DIRECT" = "403" ] && NEED_PROXY=1 ;;
    000)   fail "proxy configurado em env.local.yaml ($PROXY) não responde. Confira host e porta (scutil --proxy). Ver KI-001." ;;
    *)     warn "alcance pelo proxy configurado: HTTP $VIA_PROXY" ;;
  esac
elif [ "$NEED_PROXY" = "1" ]; then
  fail "ambiente bloqueado para esta rede (HTTP 403) e network.https_proxy está vazio. Conecte-se à VPN ou rede corporativa exigida pelo seu ambiente, ou informe o proxy em env.local.yaml. Sem uma dessas, o login não é possível. Ver KI-011 e KI-001."
fi

# 4. Emissor do certificado (inspeção TLS)
if command -v openssl >/dev/null 2>&1; then
  if [ -n "$PROXY" ]; then
    ISSUER="$(echo | openssl s_client -connect "$HOST:443" -servername "$HOST" -proxy "$PROXY" 2>/dev/null | openssl x509 -noout -issuer 2>/dev/null)"
  else
    ISSUER="$(echo | openssl s_client -connect "$HOST:443" -servername "$HOST" 2>/dev/null | openssl x509 -noout -issuer 2>/dev/null)"
  fi
  if [ -n "$ISSUER" ]; then
    info "emissor do certificado: ${ISSUER#issuer=}"
    if printf '%s' "$ISSUER" | grep -qiE "Amazon|DigiCert|Let's Encrypt|GlobalSign|Sectigo|Pega"; then
      ok "certificado de CA pública (sem inspeção TLS aparente)"
    else
      warn "o emissor não parece CA pública: provável inspeção TLS; o Java precisa do truststore do sistema (KeychainStore). Ver KI-001 e KI-004."
    fi
  fi
fi

# 5. Processos Java do MCP: receberam as opções de rede?
PIDS="$(pgrep -f infinity-rules-mcp.jar 2>/dev/null)"
if [ -z "$PIDS" ]; then
  warn "nenhum processo infinity-rules-mcp.jar em execução: faça uma chamada leve ao MCP e repita a checagem."
else
  for p in $PIDS; do
    PCMD="$(ps -o command= -p "$(ps -o ppid= -p "$p" | tr -d ' ')" 2>/dev/null | tr '[:upper:]' '[:lower:]')"
    case "$PCMD" in
      *"application support/claude/claude-code"*|*claude.app*) PARENT="Claude Desktop" ;;
      *anthropic.claude-code*|*claude-code*) PARENT="Claude Code (VS Code)" ;;
      *claude*)                PARENT="Claude (outro)" ;;
      *codex*)                 PARENT="Codex" ;;
      *copilot*)               PARENT="Copilot" ;;
      *"visual studio code"*|*vscode*|*"/code "*|*"code helper"*) PARENT="VS Code" ;;
      "")                      PARENT="desconhecido" ;;
      *)                       PARENT="outro" ;;
    esac
    OPTS="$(ps eww -p "$p" 2>/dev/null | grep -o 'JAVA_TOOL_OPTIONS=.*NONE' | head -1)"
    if [ -z "$OPTS" ]; then
      if [ "$NEED_PROXY" = "1" ]; then
        fail "processo $p (cliente: ${PARENT:-?}) sem JAVA_TOOL_OPTIONS: o login vai falhar na troca de token. Ver KI-004."
      else
        warn "processo $p (cliente: ${PARENT:-?}) sem JAVA_TOOL_OPTIONS (não é necessário se o acesso direto funciona)."
      fi
    else
      HAS_PROXY=0; HAS_KC=0
      printf '%s' "$OPTS" | grep -q 'https.proxyHost' && HAS_PROXY=1
      printf '%s' "$OPTS" | grep -q 'KeychainStore' && HAS_KC=1
      if [ "$HAS_PROXY" = "1" ] && [ "$HAS_KC" = "1" ]; then
        ok "processo $p (cliente: ${PARENT:-?}) com proxy e KeychainStore"
      else
        fail "processo $p (cliente: ${PARENT:-?}) com JAVA_TOOL_OPTIONS incompleto (proxy: $HAS_PROXY, KeychainStore: $HAS_KC). Ver KI-004."
      fi
    fi
  done
fi

echo
if [ "$PROBLEMS" -eq 0 ]; then
  echo "Resultado: rede sem pendências bloqueantes."
  exit 0
fi
echo "Resultado: $PROBLEMS pendência(s). Consulte harness/knowledge/INDEX.md (skill pega-troubleshoot)."
exit 1
